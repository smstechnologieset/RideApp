import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pro_models.dart';
import '../services/gebeta_maps_service.dart';

/// Local, single-device demo state for Zemen Pro.
///
/// There is deliberately no network backend: every partner action happens on
/// this device and is persisted with SharedPreferences. AdminWebsite and the
/// customer app keep their own independent demo datasets.
class ProStore extends ChangeNotifier {
  ProStore._();
  static final ProStore instance = ProStore._();

  static const _kDriver = 'zemenpro.driver.v1';
  static const _kRestaurant = 'zemenpro.restaurant.v1';
  static const _kJobs = 'zemenpro.jobs.v1';
  static const _kOrders = 'zemenpro.orders.v1';
  static const _kLedger = 'zemenpro.ledger.v1';
  static const _kRestLedger = 'zemenpro.restaurantLedger.v1';
  static const _kApplication = 'zemenpro.application.v1';
  static const _kRole = 'zemenpro.role.v1';
  static const _kSignedIn = 'zemenpro.signedIn.v1';
  static const _kSessionPhone = 'zemenpro.sessionPhone.v1';
  static const _kSeeded = 'zemenpro.seeded.v1';
  static const demoOtp = '8429';

  DriverProfile driver = seedDriver();
  RestaurantProfile restaurant = seedRestaurant();
  List<Job> jobs = [];
  List<RestaurantOrder> orders = [];
  List<LedgerEntry> ledger = [];
  List<LedgerEntry> restaurantLedger = [];
  PartnerApplication? application;
  PartnerRole? lastRole;
  bool signedIn = false;
  String sessionPhone = '+251911234567';
  bool ready = false;

  int _seq = 0;
  int _offerSeq = 0;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kSeeded) == true) {
      try {
        driver = DriverProfile.fromJson(
          jsonDecode(prefs.getString(_kDriver)!) as Map<String, dynamic>,
        );
        restaurant = RestaurantProfile.fromJson(
          jsonDecode(prefs.getString(_kRestaurant)!) as Map<String, dynamic>,
        );
        jobs = _decodeList(prefs, _kJobs, Job.fromJson);
        orders = _decodeList(prefs, _kOrders, RestaurantOrder.fromJson);
        ledger = _decodeList(prefs, _kLedger, LedgerEntry.fromJson);
        restaurantLedger =
            _decodeList(prefs, _kRestLedger, LedgerEntry.fromJson);
        final rawApp = prefs.getString(_kApplication);
        application = rawApp == null
            ? null
            : PartnerApplication.fromJson(
                jsonDecode(rawApp) as Map<String, dynamic>,
              );
        final savedRole = prefs.getString(_kRole);
        for (final role in PartnerRole.values) {
          if (role.name == savedRole) lastRole = role;
        }
        signedIn = prefs.getBool(_kSignedIn) == true;
        sessionPhone = prefs.getString(_kSessionPhone) ?? '+251911234567';
      } catch (_) {
        _seedFresh();
      }
    } else {
      _seedFresh();
      await _save();
    }
    ready = true;
    notifyListeners();
  }

  List<T> _decodeList<T>(
    SharedPreferences prefs,
    String key,
    T Function(Map<String, dynamic>) parse,
  ) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => parse(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  void _seedFresh() {
    driver = seedDriver();
    restaurant = seedRestaurant();
    jobs = seedJobs();
    orders = seedOrders();
    ledger = seedLedger();
    restaurantLedger = seedRestaurantLedger();
    application = null;
    lastRole = null;
    signedIn = false;
    sessionPhone = '+251911234567';
    _seq = 0;
    _offerSeq = 0;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSeeded, true);
    await prefs.setBool(_kSignedIn, signedIn);
    await prefs.setString(_kSessionPhone, sessionPhone);
    await prefs.setString(_kDriver, jsonEncode(driver.toJson()));
    await prefs.setString(_kRestaurant, jsonEncode(restaurant.toJson()));
    await prefs.setString(
      _kJobs,
      jsonEncode(jobs.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kOrders,
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kLedger,
      jsonEncode(ledger.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kRestLedger,
      jsonEncode(restaurantLedger.map((e) => e.toJson()).toList()),
    );
    if (application == null) {
      await prefs.remove(_kApplication);
    } else {
      await prefs.setString(_kApplication, jsonEncode(application!.toJson()));
    }
    if (lastRole == null) {
      await prefs.remove(_kRole);
    } else {
      await prefs.setString(_kRole, lastRole!.name);
    }
  }

  Future<void> _commit() async {
    notifyListeners();
    await _save();
  }

  void setRole(PartnerRole role) {
    lastRole = role;
    _save();
  }

  static String? normalizePhone(String input) {
    var digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('251')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return RegExp(r'^[79]\d{8}$').hasMatch(digits) ? '+251$digits' : null;
  }

  Future<void> selectDriverVehicle(VehicleKind kind) async {
    driver.vehicle = kind;
    driver.services = {...kind.services};
    switch (kind) {
      case VehicleKind.car:
        driver.model = 'Toyota Vitz 2018';
        driver.colour = 'Silver';
        driver.plate = 'AA 42009';
      case VehicleKind.motorbike:
        driver.model = 'TVS Apache 160';
        driver.colour = 'Red';
        driver.plate = 'AA 18422';
      case VehicleKind.bicycle:
        driver.model = 'Trek FX Delivery';
        driver.colour = 'Emerald';
        driver.plate = 'Courier Bike';
    }
    await _commit();
  }

  Future<void> completeLogin({
    required PartnerRole role,
    required String phone,
    required String profileName,
    String? detailLine,
  }) async {
    lastRole = role;
    sessionPhone = phone;
    signedIn = true;
    final trimmed = profileName.trim();
    if (role == PartnerRole.driver) {
      if (trimmed.isNotEmpty) driver.name = trimmed;
      driver.phone = phone;
      if (detailLine != null && detailLine.trim().isNotEmpty) {
        driver.model = detailLine.trim();
      }
    } else {
      if (trimmed.isNotEmpty) restaurant.name = trimmed;
      restaurant.phone = phone;
      if (detailLine != null && detailLine.trim().isNotEmpty) {
        restaurant.owner = detailLine.trim();
      }
    }
    await _commit();
  }

  Future<void> signOut() async {
    signedIn = false;
    await _commit();
  }

  // ---------------------------------------------------------------- driver

  int get payableBirr => ledger
      .where((e) => e.account == 'payable')
      .fold(0, (sum, e) => sum + e.amountBirr);

  int get commissionThisWeek => ledger
      .where((e) => e.account == 'commission' && thisWeek(e.date))
      .fold(0, (sum, e) => sum + e.amountBirr.abs());

  int get todayNetBirr => jobs
      .where(
        (j) =>
            j.status == JobStatus.completed &&
            j.completedAt != null &&
            sameDay(j.completedAt!, DateTime.now()),
      )
      .fold(0, (sum, j) => sum + j.netBirr);

  int get weekNetBirr => jobs
      .where(
        (j) =>
            j.status == JobStatus.completed &&
            j.completedAt != null &&
            thisWeek(j.completedAt!),
      )
      .fold(0, (sum, j) => sum + j.netBirr);

  Job? get activeJob {
    final active = jobs.where((j) => j.active).toList();
    if (active.isEmpty) return null;
    active.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return active.first;
  }

  List<Job> get completedJobs {
    final done = jobs.where((j) => j.status == JobStatus.completed).toList();
    done.sort((a, b) => (b.completedAt ?? b.createdAt)
        .compareTo(a.completedAt ?? a.createdAt));
    return done;
  }

  Future<void> setOnline(bool value) async {
    if (value && driver.onlineBlockReason != null) return;
    driver.online = value;
    await _commit();
  }

  void toggleService(JobKind kind) {
    if (driver.vehicle != VehicleKind.car && kind == JobKind.ride) return;
    if (driver.services.contains(kind)) {
      driver.services = {...driver.services}..remove(kind);
    } else {
      driver.services = {...driver.services, kind};
    }
    _commit();
  }

  Job simulateIncoming({JobKind? kind}) {
    final allowed = driver.services.toList();
    final chosen = kind ??
        (allowed.isEmpty ? JobKind.food : allowed[_offerSeq % allowed.length]);
    if (!allowed.contains(chosen)) {
      throw StateError(
        '${chosen.label} is not available for this vehicle or is paused',
      );
    }
    _offerSeq++;
    _seq++;
    final now = DateTime.now();
    final base = _jobBlueprint(_seq);
    final fare = switch (chosen) {
      JobKind.ride => 120 + (_seq * 17) % 190,
      JobKind.food => 59 + (_seq * 7) % 40,
      JobKind.package => 95 + (_seq * 11) % 120,
    };
    final commission = math.max(9, (fare * driver.commissionPercent / 100).round());
    final job = Job(
      id: switch (chosen) {
        JobKind.ride => 'ZG-25${(100 + _seq).toString().padLeft(3, '0')}',
        JobKind.food => 'FOOD-25${(100 + _seq).toString().padLeft(3, '0')}',
        JobKind.package => 'PKG-25${(100 + _seq).toString().padLeft(3, '0')}',
      },
      kind: chosen,
      customerName: base.$1,
      customerPhone: base.$2,
      pickup: base.$3,
      destination: base.$4,
      fareBirr: fare,
      commissionBirr: commission,
      payment: _seq.isEven ? PaymentMethod.cash : PaymentMethod.chapa,
      createdAt: now,
      otp: (1000 + (_seq * 617) % 9000).toString(),
      items: chosen == JobKind.food
          ? const ['Beyaynetu x1', 'Macchiato x1']
          : chosen == JobKind.package
              ? const ['Small parcel · documents']
              : const [],
      restaurantName: chosen == JobKind.food ? 'Kategna Restaurant' : '',
      distanceKm: 3.4 + (_seq % 6) * 1.3,
      minutes: 9 + (_seq % 5) * 4,
      route: const [],
      progress: 0,
    );
    jobs = [job, ...jobs];
    _commit();
    unawaited(refreshJobRoute(job.id));
    return job;
  }

  /// Fetches real Addis Ababa road geometry from Gebeta Directions for a job.
  Future<void> refreshJobRoute(String jobId) async {
    final index = jobs.indexWhere((j) => j.id == jobId);
    if (index < 0) return;
    final job = jobs[index];
    if (job.route.length > 1) return;
    final result = await GebetaMapsService.getDirections(
      originLat: job.pickup.latitude,
      originLon: job.pickup.longitude,
      destLat: job.destination.latitude,
      destLon: job.destination.longitude,
    );
    if (result == null || result.polylineCoordinates.length < 2) return;
    job.route = result.polylineCoordinates;
    if (result.distanceKm > 0) {
      job.distanceKm = double.parse(result.distanceKm.toStringAsFixed(1));
    }
    if (result.durationMinutes > 0) {
      job.minutes = math.max(3, result.durationMinutes);
    }
    await _commit();
  }

  (String, String, PlacePoint, PlacePoint) _jobBlueprint(int n) {
    final customers = [
      ('Meron Alemu', '+251911778899'),
      ('Yohannes Kebede', '+251912889900'),
      ('Betelhem Fikru', '+251913990011'),
      ('Nahom Assefa', '+251914001122'),
      ('Rahel Getachew', '+251915112233'),
      ('Samuel Girma', '+251916223344'),
    ];
    final c = customers[n % customers.length];
    final pickup = demoPlaces[n % demoPlaces.length];
    final destination = demoPlaces[(n + 3) % demoPlaces.length];
    return (c.$1, c.$2, pickup, destination);
  }

  Future<void> acceptJob(String id) async {
    final job = jobs.firstWhere((j) => j.id == id);
    if (job.status != JobStatus.offered) return;
    job.status = JobStatus.accepted;
    await _commit();
  }

  Future<void> declineJob(String id) async {
    final job = jobs.firstWhere((j) => j.id == id);
    job.status = JobStatus.cancelled;
    await _commit();
  }

  Future<void> advanceJob(String id) async {
    final job = jobs.firstWhere((j) => j.id == id);
    job.status = switch (job.status) {
      JobStatus.accepted => JobStatus.arrived,
      JobStatus.arrived => JobStatus.inProgress,
      JobStatus.inProgress => JobStatus.inProgress,
      _ => job.status,
    };
    job.progress = job.status == JobStatus.inProgress ? 0.08 : 0;
    await _commit();
  }

  Future<bool> completeJob(
    String id, {
    String? otp,
    bool cashCollected = true,
  }) async {
    final job = jobs.firstWhere((j) => j.id == id);
    if (job.status != JobStatus.inProgress) return false;
    if (job.needsOtp && (otp ?? '') != job.otp) return false;
    job.status = JobStatus.completed;
    job.completedAt = DateTime.now();
    job.progress = 1;
    job.cashCollected = job.payment == PaymentMethod.cash && cashCollected;
    // Cash commission is drawn from prepaid credit. Chapa commission is
    // already withheld from the payout, so deducting it from credit too would
    // charge the partner twice.
    if (job.payment == PaymentMethod.cash) {
      driver.creditBirr = math.max(0, driver.creditBirr - job.commissionBirr);
      // A balance below the minimum blocks new work, so take the partner
      // offline immediately rather than leaving a stale online state.
      if (driver.creditBirr < 50) driver.online = false;
    }
    driver.trips++;
    ledger = [
      if (job.payment == PaymentMethod.cash)
        LedgerEntry(
          id: 'LED-${DateTime.now().microsecondsSinceEpoch}',
          label: 'Cash collected · ${job.id}',
          amountBirr: job.fareBirr,
          date: DateTime.now(),
          account: 'collection',
        )
      else
        LedgerEntry(
          id: 'LED-${DateTime.now().microsecondsSinceEpoch}',
          label: 'Chapa earning · ${job.id}',
          amountBirr: job.netBirr,
          date: DateTime.now(),
          account: 'payable',
        ),
      LedgerEntry(
        id: 'LED-${DateTime.now().microsecondsSinceEpoch + 1}',
        label: 'Commission · ${job.id}',
        amountBirr: -job.commissionBirr,
        date: DateTime.now(),
        account: 'commission',
      ),
      ...ledger,
    ];
    await _commit();
    return true;
  }

  Future<void> topUp(int amountBirr) async {
    if (amountBirr <= 0) return;
    driver.creditBirr += amountBirr;
    ledger = [
      LedgerEntry(
        id: 'LED-${DateTime.now().microsecondsSinceEpoch}',
        label: 'Prepaid credit top-up',
        amountBirr: amountBirr,
        date: DateTime.now(),
      ),
      ...ledger,
    ];
    await _commit();
  }

  void setProgress(String id, double value) {
    final job = jobs.firstWhere((j) => j.id == id);
    job.progress = value.clamp(0, 1);
    notifyListeners();
  }

  // ------------------------------------------------------------ restaurant

  int get restaurantTodayNet => restaurantLedger
      .where((e) => e.account == 'restaurant' && sameDay(e.date, DateTime.now()))
      .fold(0, (sum, e) => sum + e.amountBirr);

  int get restaurantWeekNet => restaurantLedger
      .where((e) => e.account == 'restaurant' && thisWeek(e.date))
      .fold(0, (sum, e) => sum + e.amountBirr);

  int get restaurantCommissionWeek => restaurantLedger
      .where((e) => e.account == 'commission' && thisWeek(e.date))
      .fold(0, (sum, e) => sum + e.amountBirr.abs());

  List<RestaurantOrder> get liveOrders {
    final live = orders.where((o) => o.active).toList();
    live.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return live;
  }

  List<RestaurantOrder> get deliveredOrders {
    final done = orders.where((o) => o.stage == OrderStage.delivered).toList();
    done.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return done;
  }

  Future<void> setRestaurantOpen(bool value) async {
    restaurant.open = value;
    await _commit();
  }

  Future<void> setAutoAccept(bool value) async {
    restaurant.autoAccept = value;
    await _commit();
  }

  Future<void> setPrepMinutes(int minutes) async {
    restaurant.prepMinutes = minutes.clamp(5, 90);
    await _commit();
  }

  Future<void> setHours(String opening, String closing) async {
    restaurant.opening = opening;
    restaurant.closing = closing;
    await _commit();
  }

  RestaurantOrder simulateOrder() {
    _seq++;
    final menu = restaurant.menu.where((m) => m.available).toList();
    if (menu.isEmpty) {
      throw StateError('No available menu items to order');
    }
    final picks = <MenuItem>[menu[_seq % menu.length]];
    if (menu.length > 2 && _seq.isEven) picks.add(menu[(_seq + 2) % menu.length]);
    final lines = picks
        .map((m) => OrderLine(m.name, 1 + (_seq % 2), m.priceBirr))
        .toList();
    final names = [
      'Meron Alemu',
      'Yohannes Kebede',
      'Betelhem Fikru',
      'Nahom Assefa',
      'Rahel Getachew',
    ];
    final addresses = [
      'Bole Atlas, Building 4, Apartment 2',
      'Bole Rwanda, Sunrise Tower, 8th floor',
      'Kazanchis, UNECA Staff Housing',
      'Sarbet, Adams Pavilion',
      'Meskel Square, Addis Ababa',
    ];
    final order = RestaurantOrder(
      id: 'FOOD-${1200 + _seq}',
      customerName: names[_seq % names.length],
      customerPhone: '+251911${(700000 + _seq * 137).toString().padLeft(6, '0')}',
      address: addresses[_seq % addresses.length],
      lines: lines,
      payment: _seq.isEven ? PaymentMethod.cash : PaymentMethod.chapa,
      stage: OrderStage.submitted,
      createdAt: DateTime.now(),
      otp: (1000 + (_seq * 431) % 9000).toString(),
      note: _seq % 3 == 0 ? 'Please pack the shiro separately.' : '',
    );
    orders = [order, ...orders];
    if (restaurant.autoAccept) {
      order.stage = OrderStage.accepted;
    }
    _commit();
    return order;
  }

  Future<void> acceptOrder(String id) async {
    final order = orders.firstWhere((o) => o.id == id);
    if (order.stage != OrderStage.submitted) return;
    order.stage = OrderStage.accepted;
    await _commit();
  }

  Future<void> startPreparing(String id) async {
    final order = orders.firstWhere((o) => o.id == id);
    if (order.stage != OrderStage.accepted) return;
    order.stage = OrderStage.preparing;
    await _commit();
  }

  Future<void> markReady(String id) async {
    final order = orders.firstWhere((o) => o.id == id);
    if (order.stage != OrderStage.preparing) return;
    order.stage = OrderStage.ready;
    order.courierName = 'Bereket Mekonnen';
    await _commit();
  }

  Future<void> rejectOrder(String id) async {
    final order = orders.firstWhere((o) => o.id == id);
    order.stage = OrderStage.cancelled;
    await _commit();
  }

  /// Demo-only courier advance. A real integration would receive these stages
  /// from the driver app through a backend.
  Future<void> advanceCourier(String id) async {
    final order = orders.firstWhere((o) => o.id == id);
    if (order.stage == OrderStage.ready) {
      order.stage = OrderStage.collected;
    } else if (order.stage == OrderStage.collected) {
      order.stage = OrderStage.delivered;
      _settleOrder(order);
    }
    await _commit();
  }

  void _settleOrder(RestaurantOrder order) {
    final commission =
        (order.subtotalBirr * restaurant.commissionPercent / 100).round();
    final net = order.subtotalBirr - commission;
    restaurantLedger = [
      LedgerEntry(
        id: 'RLED-${DateTime.now().microsecondsSinceEpoch}',
        label: 'Order ${order.id} · ${order.payment.label}',
        amountBirr: net,
        date: DateTime.now(),
        account: 'restaurant',
      ),
      LedgerEntry(
        id: 'RLED-${DateTime.now().microsecondsSinceEpoch + 1}',
        label: 'Commission · ${order.id}',
        amountBirr: -commission,
        date: DateTime.now(),
        account: 'commission',
      ),
      ...restaurantLedger,
    ];
  }

  Future<void> addMenuItem(MenuItem item) async {
    restaurant.menu = [...restaurant.menu, item];
    await _commit();
  }

  Future<void> updateMenuItem(MenuItem item) async {
    final index = restaurant.menu.indexWhere((m) => m.id == item.id);
    if (index < 0) return;
    restaurant.menu[index] = item;
    await _commit();
  }

  Future<void> toggleMenuAvailability(String id) async {
    final item = restaurant.menu.firstWhere((m) => m.id == id);
    item.available = !item.available;
    await _commit();
  }

  Future<void> deleteMenuItem(String id) async {
    restaurant.menu = restaurant.menu.where((m) => m.id != id).toList();
    await _commit();
  }

  // ------------------------------------------------------------ application

  PartnerApplication startApplication(PartnerRole role) {
    application = PartnerApplication(
      role: role,
      name: '',
      phone: '',
      area: '',
      vehicle: VehicleKind.car,
      documents: role == PartnerRole.driver
          ? defaultDriverDocuments().map((d) {
              d.state = DocumentState.missing;
              return d;
            }).toList()
          : defaultRestaurantDocuments().map((d) {
              d.state = DocumentState.missing;
              return d;
            }).toList(),
    );
    _commit();
    return application!;
  }

  Future<void> updateApplication(PartnerApplication value) async {
    application = value;
    await _commit();
  }

  Future<void> submitApplication() async {
    final app = application;
    if (app == null || !app.canSubmit) return;
    app.status = PartnerStatus.submitted;
    app.submittedAt = DateTime.now();
    await _commit();
  }

  /// Demo-only review advance so the presentation can show every state.
  Future<void> advanceApplicationReview() async {
    final app = application;
    if (app == null) return;
    app.status = switch (app.status) {
      PartnerStatus.submitted => PartnerStatus.secondReview,
      PartnerStatus.secondReview => PartnerStatus.approved,
      _ => app.status,
    };
    await _commit();
  }

  /// Demo-only decision control. Only the review stages can move, so an
  /// approved or rejected application cannot be silently reopened.
  Future<void> decideApplication(PartnerStatus decision) async {
    final app = application;
    if (app == null) return;
    final reviewing = app.status == PartnerStatus.submitted ||
        app.status == PartnerStatus.secondReview;
    if (!reviewing) return;
    if (!const {
      PartnerStatus.secondReview,
      PartnerStatus.corrections,
      PartnerStatus.approved,
      PartnerStatus.rejected,
    }.contains(decision)) {
      return;
    }
    app.status = decision;
    if (decision == PartnerStatus.approved) app.note = 'Approved by demo review';
    if (decision == PartnerStatus.corrections) {
      app.note = 'Please upload a clearer copy of your documents.';
    }
    if (decision == PartnerStatus.rejected) {
      app.note = 'Demo decision: application not approved.';
    }
    await _commit();
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _seedFresh();
    await _save();
    notifyListeners();
  }
}
