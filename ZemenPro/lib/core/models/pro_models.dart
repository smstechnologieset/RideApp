import 'dart:math' as math;

/// Canonical Zemen Pro vocabulary. These names intentionally match the
/// AdminWebsite where the two systems share a concept.
enum PartnerRole { driver, restaurant }

enum VehicleKind { car, motorbike, bicycle }

enum PartnerStatus {
  draft,
  submitted,
  secondReview,
  corrections,
  approved,
  rejected,
}

enum DocumentState { valid, missing, expired, review }

enum JobKind { ride, food, package }

enum JobStatus { offered, accepted, arrived, inProgress, completed, cancelled }

enum PaymentMethod { cash, chapa }

enum OrderStage {
  submitted,
  accepted,
  preparing,
  ready,
  collected,
  delivered,
  cancelled,
}

extension PartnerRoleX on PartnerRole {
  String get label => this == PartnerRole.driver ? 'Driver' : 'Restaurant';
}

extension VehicleKindX on VehicleKind {
  String get label => switch (this) {
    VehicleKind.car => 'Car',
    VehicleKind.motorbike => 'Motorbike',
    VehicleKind.bicycle => 'Bicycle',
  };

  String get hint => switch (this) {
    VehicleKind.car => 'Rides, food and packages',
    VehicleKind.motorbike => 'Food and packages only',
    VehicleKind.bicycle => 'Food and packages only',
  };

  Set<JobKind> get services => switch (this) {
    VehicleKind.car => {JobKind.ride, JobKind.food, JobKind.package},
    VehicleKind.motorbike => {JobKind.food, JobKind.package},
    VehicleKind.bicycle => {JobKind.food, JobKind.package},
  };

  String get asset => switch (this) {
    VehicleKind.car => 'assets/images/vehicles/standard.webp',
    VehicleKind.motorbike => 'assets/images/vehicles/moto.webp',
    VehicleKind.bicycle => 'assets/images/services/parcel.webp',
  };
}

extension PartnerStatusX on PartnerStatus {
  String get label => switch (this) {
    PartnerStatus.draft => 'Draft',
    PartnerStatus.submitted => 'Submitted',
    PartnerStatus.secondReview => 'Second review',
    PartnerStatus.corrections => 'Corrections needed',
    PartnerStatus.approved => 'Approved',
    PartnerStatus.rejected => 'Rejected',
  };

  bool get canWork => this == PartnerStatus.approved;
}

extension DocumentStateX on DocumentState {
  String get label => switch (this) {
    DocumentState.valid => 'Valid',
    DocumentState.missing => 'Missing',
    DocumentState.expired => 'Expired',
    DocumentState.review => 'Review',
  };
}

extension JobKindX on JobKind {
  String get label => switch (this) {
    JobKind.ride => 'Ride',
    JobKind.food => 'Food delivery',
    JobKind.package => 'Package',
  };

  String get short => switch (this) {
    JobKind.ride => 'RIDE',
    JobKind.food => 'FOOD',
    JobKind.package => 'PACKAGE',
  };
}

extension JobStatusX on JobStatus {
  String get label => switch (this) {
    JobStatus.offered => 'New request',
    JobStatus.accepted => 'Accepted',
    JobStatus.arrived => 'Arrived at pickup',
    JobStatus.inProgress => 'In progress',
    JobStatus.completed => 'Completed',
    JobStatus.cancelled => 'Cancelled',
  };
}

extension PaymentMethodX on PaymentMethod {
  String get label => this == PaymentMethod.cash ? 'Cash' : 'Chapa';
}

extension OrderStageX on OrderStage {
  String get label => switch (this) {
    OrderStage.submitted => 'Submitted',
    OrderStage.accepted => 'Accepted',
    OrderStage.preparing => 'Preparing',
    OrderStage.ready => 'Ready',
    OrderStage.collected => 'Collected',
    OrderStage.delivered => 'Delivered',
    OrderStage.cancelled => 'Cancelled',
  };
}

String birr(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}ETB $buffer';
}

String proDate(DateTime value) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${months[local.month - 1]} ${local.year}, $hour:$minute';
}

String shortDate(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${local.day} ${months[local.month - 1]}';
}

String _two(int value) => value.toString().padLeft(2, '0');

String clock(DateTime value) =>
    '${_two(value.hour)}:${_two(value.minute)}';

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool thisWeek(DateTime value) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: now.weekday - 1));
  return !value.isBefore(start);
}

String _initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  final letters = parts
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
  return letters.isEmpty ? '?' : letters;
}

class PlacePoint {
  const PlacePoint(this.name, this.latitude, this.longitude);

  final String name;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
        'name': name,
        'lat': latitude,
        'lon': longitude,
      };

  factory PlacePoint.fromJson(Map<String, dynamic> json) => PlacePoint(
        json['name'] as String? ?? 'Addis Ababa',
        (json['lat'] as num?)?.toDouble() ?? 9.0108,
        (json['lon'] as num?)?.toDouble() ?? 38.7613,
      );
}

const demoPlaces = [
  PlacePoint('Bole Bulbula, Gate 2', 8.9890, 38.7903),
  PlacePoint('Piassa, Churchill Avenue', 9.0300, 38.7500),
  PlacePoint('Bole Medhanealem Mall', 8.9979, 38.7867),
  PlacePoint('Meskel Square', 9.0108, 38.7613),
  PlacePoint('Kazanchis, UNECA', 9.0175, 38.7725),
  PlacePoint('Sarbet, Adams Pavilion', 8.9950, 38.7350),
  PlacePoint('Bole Airport, Terminal 2', 8.9806, 38.7993),
  PlacePoint('CMC, Megenagna Road', 9.0210, 38.8620),
];

class PartnerDocument {
  PartnerDocument({
    required this.name,
    this.state = DocumentState.missing,
    this.expires = '',
  });

  final String name;
  DocumentState state;
  String expires;

  Map<String, dynamic> toJson() => {
        'name': name,
        'state': state.name,
        'expires': expires,
      };

  factory PartnerDocument.fromJson(Map<String, dynamic> json) => PartnerDocument(
        name: json['name'] as String? ?? 'Document',
        state: DocumentState.values.firstWhere(
          (e) => e.name == json['state'],
          orElse: () => DocumentState.missing,
        ),
        expires: json['expires'] as String? ?? '',
      );
}

List<PartnerDocument> defaultDriverDocuments() => [
      PartnerDocument(name: 'Identification', state: DocumentState.valid),
      PartnerDocument(name: 'Driving licence', state: DocumentState.valid),
      PartnerDocument(name: 'Profile photo', state: DocumentState.valid),
      PartnerDocument(name: 'Vehicle registration', state: DocumentState.valid),
      PartnerDocument(name: 'Insurance', state: DocumentState.valid),
      PartnerDocument(name: 'Vehicle photos', state: DocumentState.valid),
      PartnerDocument(name: 'Payment details', state: DocumentState.valid),
      PartnerDocument(name: 'TIN certificate', state: DocumentState.valid),
    ];

List<PartnerDocument> defaultRestaurantDocuments() => [
      PartnerDocument(name: 'Business licence', state: DocumentState.valid),
      PartnerDocument(name: 'TIN certificate', state: DocumentState.valid),
      PartnerDocument(name: 'Owner identification', state: DocumentState.valid),
      PartnerDocument(name: 'Food safety certificate', state: DocumentState.valid),
      PartnerDocument(name: 'Premises photos', state: DocumentState.valid),
      PartnerDocument(name: 'Bank / payment details', state: DocumentState.valid),
    ];

class DriverProfile {
  DriverProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.plate,
    required this.model,
    required this.colour,
    required this.status,
    required this.services,
    required this.documents,
    this.online = false,
    this.rating = 4.9,
    this.trips = 0,
    this.creditBirr = 505,
    this.commissionPercent = 15,
  });

  final String id;
  String name;
  String phone;
  VehicleKind vehicle;
  String plate;
  String model;
  String colour;
  PartnerStatus status;
  Set<JobKind> services;
  List<PartnerDocument> documents;
  bool online;
  double rating;
  int trips;
  int creditBirr;
  int commissionPercent;

  bool get approved => status == PartnerStatus.approved;

  bool get documentsValid =>
      documents.every((d) => d.state == DocumentState.valid);

  String? get onlineBlockReason {
    if (!approved) return 'Application is ${status.label.toLowerCase()}';
    if (!documentsValid) return 'Some documents need attention';
    if (creditBirr < 50) return 'Prepaid credit is below ETB 50';
    return null;
  }

  String get initials => _initialsOf(name);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'vehicle': vehicle.name,
        'plate': plate,
        'model': model,
        'colour': colour,
        'status': status.name,
        'services': services.map((e) => e.name).toList(),
        'documents': documents.map((d) => d.toJson()).toList(),
        'online': online,
        'rating': rating,
        'trips': trips,
        'credit': creditBirr,
        'commission': commissionPercent,
      };

  factory DriverProfile.fromJson(Map<String, dynamic> json) => DriverProfile(
        id: json['id'] as String? ?? 'DRV-009',
        name: json['name'] as String? ?? 'Bereket Mekonnen',
        phone: json['phone'] as String? ?? '+251911000009',
        vehicle: VehicleKind.values.firstWhere(
          (e) => e.name == json['vehicle'],
          orElse: () => VehicleKind.car,
        ),
        plate: json['plate'] as String? ?? 'AA 42009',
        model: json['model'] as String? ?? 'Toyota Vitz',
        colour: json['colour'] as String? ?? 'Silver',
        status: PartnerStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => PartnerStatus.submitted,
        ),
        services: (json['services'] as List? ?? [])
            .map((e) => JobKind.values.firstWhere(
                  (k) => k.name == e,
                  orElse: () => JobKind.food,
                ))
            .toSet(),
        documents: (json['documents'] as List? ?? [])
            .map((e) => PartnerDocument.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        online: json['online'] == true,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
        trips: json['trips'] as int? ?? 0,
        creditBirr: json['credit'] as int? ?? 505,
        commissionPercent: json['commission'] as int? ?? 15,
      );
}

class LedgerEntry {
  LedgerEntry({
    required this.id,
    required this.label,
    required this.amountBirr,
    required this.date,
    this.account = 'wallet',
  });

  final String id;
  final String label;
  final int amountBirr;
  final DateTime date;

  /// wallet, payable, collection, commission or payout.
  final String account;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'amount': amountBirr,
        'date': date.toIso8601String(),
        'account': account,
      };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
        id: json['id'] as String? ?? 'LED-0',
        label: json['label'] as String? ?? 'Entry',
        amountBirr: json['amount'] as int? ?? 0,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        account: json['account'] as String? ?? 'wallet',
      );
}

class Job {
  Job({
    required this.id,
    required this.kind,
    required this.customerName,
    required this.customerPhone,
    required this.pickup,
    required this.destination,
    required this.fareBirr,
    required this.commissionBirr,
    required this.payment,
    required this.createdAt,
    this.status = JobStatus.offered,
    this.otp = '',
    this.items = const [],
    this.restaurantName = '',
    this.distanceKm = 0,
    this.minutes = 0,
    this.completedAt,
    this.cashCollected = false,
    this.route = const [],
    this.progress = 0,
  });

  final String id;
  final JobKind kind;
  final String customerName;
  final String customerPhone;
  final PlacePoint pickup;
  final PlacePoint destination;
  final int fareBirr;
  final int commissionBirr;
  final PaymentMethod payment;
  final DateTime createdAt;
  JobStatus status;
  final String otp;
  final List<String> items;
  final String restaurantName;
  final double distanceKm;
  final int minutes;
  DateTime? completedAt;
  bool cashCollected;
  final List<List<double>> route;
  double progress;

  int get netBirr => math.max(0, fareBirr - commissionBirr);
  bool get active => status != JobStatus.completed && status != JobStatus.cancelled;
  bool get needsOtp => kind != JobKind.ride;
  String get customerInitials => _initialsOf(customerName);

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'customer': customerName,
        'phone': customerPhone,
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
        'fare': fareBirr,
        'commission': commissionBirr,
        'payment': payment.name,
        'created': createdAt.toIso8601String(),
        'status': status.name,
        'otp': otp,
        'items': items,
        'restaurant': restaurantName,
        'distance': distanceKm,
        'minutes': minutes,
        'completed': completedAt?.toIso8601String(),
        'cashCollected': cashCollected,
        'route': route,
        'progress': progress,
      };

  factory Job.fromJson(Map<String, dynamic> json) => Job(
        id: json['id'] as String? ?? 'JOB-0',
        kind: JobKind.values.firstWhere(
          (e) => e.name == json['kind'],
          orElse: () => JobKind.ride,
        ),
        customerName: json['customer'] as String? ?? 'Demo customer',
        customerPhone: json['phone'] as String? ?? '+251911234567',
        pickup: PlacePoint.fromJson(
          Map<String, dynamic>.from(json['pickup'] as Map? ?? {}),
        ),
        destination: PlacePoint.fromJson(
          Map<String, dynamic>.from(json['destination'] as Map? ?? {}),
        ),
        fareBirr: json['fare'] as int? ?? 0,
        commissionBirr: json['commission'] as int? ?? 0,
        payment: PaymentMethod.values.firstWhere(
          (e) => e.name == json['payment'],
          orElse: () => PaymentMethod.cash,
        ),
        createdAt:
            DateTime.tryParse(json['created'] as String? ?? '') ?? DateTime.now(),
        status: JobStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => JobStatus.completed,
        ),
        otp: json['otp'] as String? ?? '',
        items: (json['items'] as List? ?? []).map((e) => e.toString()).toList(),
        restaurantName: json['restaurant'] as String? ?? '',
        distanceKm: (json['distance'] as num?)?.toDouble() ?? 0,
        minutes: json['minutes'] as int? ?? 0,
        completedAt: json['completed'] == null
            ? null
            : DateTime.tryParse(json['completed'] as String),
        cashCollected: json['cashCollected'] == true,
        route: (json['route'] as List? ?? [])
            .map((p) => (p as List).map((n) => (n as num).toDouble()).toList())
            .toList(),
        progress: (json['progress'] as num?)?.toDouble() ?? 0,
      );
}

class PartnerApplication {
  PartnerApplication({
    required this.role,
    required this.name,
    required this.phone,
    required this.area,
    required this.vehicle,
    required this.documents,
    this.status = PartnerStatus.draft,
    this.submittedAt,
    this.note = '',
  });

  final PartnerRole role;
  String name;
  String phone;
  String area;
  VehicleKind vehicle;
  List<PartnerDocument> documents;
  PartnerStatus status;
  DateTime? submittedAt;
  String note;

  bool get canSubmit =>
      name.trim().length > 2 &&
      phone.trim().length >= 9 &&
      area.trim().isNotEmpty &&
      documents.every((d) => d.state == DocumentState.valid);

  Map<String, dynamic> toJson() => {
        'role': role.name,
        'name': name,
        'phone': phone,
        'area': area,
        'vehicle': vehicle.name,
        'documents': documents.map((e) => e.toJson()).toList(),
        'status': status.name,
        'submitted': submittedAt?.toIso8601String(),
        'note': note,
      };

  factory PartnerApplication.fromJson(Map<String, dynamic> json) =>
      PartnerApplication(
        role: PartnerRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => PartnerRole.driver,
        ),
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        area: json['area'] as String? ?? '',
        vehicle: VehicleKind.values.firstWhere(
          (e) => e.name == json['vehicle'],
          orElse: () => VehicleKind.car,
        ),
        documents: (json['documents'] as List? ?? [])
            .map((e) => PartnerDocument.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        status: PartnerStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => PartnerStatus.draft,
        ),
        submittedAt: json['submitted'] == null
            ? null
            : DateTime.tryParse(json['submitted'] as String),
        note: json['note'] as String? ?? '',
      );
}

class MenuItem {
  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.priceBirr,
    required this.category,
    this.available = true,
    this.fasting = false,
    this.halal = true,
    this.image = '',
  });

  final String id;
  String name;
  String description;
  int priceBirr;
  String category;
  bool available;
  bool fasting;
  bool halal;
  String image;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': priceBirr,
        'category': category,
        'available': available,
        'fasting': fasting,
        'halal': halal,
        'image': image,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String? ?? 'DISH-0',
        name: json['name'] as String? ?? 'Dish',
        description: json['description'] as String? ?? '',
        priceBirr: json['price'] as int? ?? 0,
        category: json['category'] as String? ?? 'Habesha',
        available: json['available'] != false,
        fasting: json['fasting'] == true,
        halal: json['halal'] != false,
        image: json['image'] as String? ?? '',
      );
}

class OrderLine {
  OrderLine(this.name, this.quantity, this.priceBirr);

  final String name;
  final int quantity;
  final int priceBirr;

  int get totalBirr => quantity * priceBirr;

  Map<String, dynamic> toJson() => {
        'name': name,
        'qty': quantity,
        'price': priceBirr,
      };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        json['name'] as String? ?? 'Item',
        json['qty'] as int? ?? 1,
        json['price'] as int? ?? 0,
      );
}

class RestaurantOrder {
  RestaurantOrder({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.lines,
    required this.payment,
    required this.stage,
    required this.createdAt,
    required this.otp,
    this.note = '',
    this.courierName = '',
  });

  final String id;
  final String customerName;
  final String customerPhone;
  final String address;
  final List<OrderLine> lines;
  final PaymentMethod payment;
  OrderStage stage;
  final DateTime createdAt;
  final String otp;
  final String note;
  String courierName;

  int get subtotalBirr => lines.fold(0, (sum, line) => sum + line.totalBirr);
  int get deliveryFeeBirr => 59;
  int get totalBirr => subtotalBirr + deliveryFeeBirr;
  String get customerInitials => _initialsOf(customerName);
  bool get active =>
      stage != OrderStage.delivered && stage != OrderStage.cancelled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customerName,
        'phone': customerPhone,
        'address': address,
        'lines': lines.map((e) => e.toJson()).toList(),
        'payment': payment.name,
        'stage': stage.name,
        'created': createdAt.toIso8601String(),
        'otp': otp,
        'note': note,
        'courier': courierName,
      };

  factory RestaurantOrder.fromJson(Map<String, dynamic> json) => RestaurantOrder(
        id: json['id'] as String? ?? 'FOOD-0',
        customerName: json['customer'] as String? ?? 'Demo customer',
        customerPhone: json['phone'] as String? ?? '+251911234567',
        address: json['address'] as String? ?? 'Bole, Addis Ababa',
        lines: (json['lines'] as List? ?? [])
            .map((e) => OrderLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        payment: PaymentMethod.values.firstWhere(
          (e) => e.name == json['payment'],
          orElse: () => PaymentMethod.cash,
        ),
        stage: OrderStage.values.firstWhere(
          (e) => e.name == json['stage'],
          orElse: () => OrderStage.submitted,
        ),
        createdAt:
            DateTime.tryParse(json['created'] as String? ?? '') ?? DateTime.now(),
        otp: json['otp'] as String? ?? '4821',
        note: json['note'] as String? ?? '',
        courierName: json['courier'] as String? ?? '',
      );
}

class RestaurantProfile {
  RestaurantProfile({
    required this.id,
    required this.name,
    required this.owner,
    required this.phone,
    required this.category,
    required this.area,
    required this.status,
    required this.menu,
    this.open = true,
    this.autoAccept = false,
    this.prepMinutes = 20,
    this.opening = '09:00',
    this.closing = '21:00',
    this.commissionPercent = 15,
    this.rating = 4.8,
  });

  final String id;
  String name;
  String owner;
  String phone;
  String category;
  String area;
  PartnerStatus status;
  List<MenuItem> menu;
  bool open;
  bool autoAccept;
  int prepMinutes;
  String opening;
  String closing;
  int commissionPercent;
  double rating;

  String get initials => _initialsOf(name);

  bool get approved => status == PartnerStatus.approved;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'owner': owner,
        'phone': phone,
        'category': category,
        'area': area,
        'status': status.name,
        'menu': menu.map((e) => e.toJson()).toList(),
        'open': open,
        'autoAccept': autoAccept,
        'prep': prepMinutes,
        'opening': opening,
        'closing': closing,
        'commission': commissionPercent,
        'rating': rating,
      };

  factory RestaurantProfile.fromJson(Map<String, dynamic> json) =>
      RestaurantProfile(
        id: json['id'] as String? ?? 'RES-001',
        name: json['name'] as String? ?? 'Kategna Restaurant',
        owner: json['owner'] as String? ?? 'Dawit Tadesse',
        phone: json['phone'] as String? ?? '+251933000000',
        category: json['category'] as String? ?? 'Ethiopian',
        area: json['area'] as String? ?? 'Bole Atlas, Addis Ababa',
        status: PartnerStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => PartnerStatus.submitted,
        ),
        menu: (json['menu'] as List? ?? [])
            .map((e) => MenuItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        open: json['open'] != false,
        autoAccept: json['autoAccept'] == true,
        prepMinutes: json['prep'] as int? ?? 20,
        opening: json['opening'] as String? ?? '09:00',
        closing: json['closing'] as String? ?? '21:00',
        commissionPercent: json['commission'] as int? ?? 15,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      );
}

// ---------------------------------------------------------------------------
// Deterministic demo fixtures. These are front-end mocks only; no admin API,
// payment provider or SMS gateway is contacted.
// ---------------------------------------------------------------------------

DriverProfile seedDriver() => DriverProfile(
      id: 'DRV-009',
      name: 'Bereket Mekonnen',
      phone: '+251911000009',
      vehicle: VehicleKind.car,
      plate: 'AA 42009',
      model: 'Toyota Vitz 2018',
      colour: 'Silver',
      status: PartnerStatus.approved,
      services: VehicleKind.car.services,
      documents: defaultDriverDocuments(),
      online: false,
      rating: 4.9,
      trips: 142,
      creditBirr: 505,
      commissionPercent: 15,
    );

RestaurantProfile seedRestaurant() => RestaurantProfile(
      id: 'RES-001',
      name: 'Kategna Restaurant',
      owner: 'Dawit Tadesse',
      phone: '+251933000000',
      category: 'Ethiopian',
      area: 'Bole Atlas, Addis Ababa',
      status: PartnerStatus.approved,
      commissionPercent: 15,
      open: true,
      autoAccept: false,
      prepMinutes: 20,
      opening: '09:00',
      closing: '21:00',
      rating: 4.8,
      menu: [
        MenuItem(
          id: 'DISH-001',
          name: 'Beyaynetu',
          description:
              'A colorful selection of lentils, vegetables and shiro on fresh injera.',
          priceBirr: 280,
          category: 'Habesha',
          fasting: true,
          image: 'assets/images/food/habesha.webp',
        ),
        MenuItem(
          id: 'DISH-002',
          name: 'Special tibs',
          description: 'Tender beef, rosemary, onions and peppers with injera.',
          priceBirr: 420,
          category: 'Habesha',
          image: 'assets/images/food/habesha.webp',
        ),
        MenuItem(
          id: 'DISH-003',
          name: 'Shiro',
          description: 'Slow-cooked chickpea stew with Ethiopian spices.',
          priceBirr: 190,
          category: 'Habesha',
          fasting: true,
          image: 'assets/images/food/habesha.webp',
        ),
        MenuItem(
          id: 'DISH-004',
          name: 'Doro wat',
          description: 'Slow-simmered chicken stew with a boiled egg.',
          priceBirr: 460,
          category: 'Habesha',
          image: 'assets/images/food/habesha.webp',
        ),
        MenuItem(
          id: 'DISH-005',
          name: 'Macchiato',
          description: 'Rich Ethiopian espresso with silky steamed milk.',
          priceBirr: 90,
          category: 'Coffee',
          image: 'assets/images/food/coffee.webp',
        ),
      ],
    );

List<Job> seedJobs() {
  final now = DateTime.now();
  return [
    Job(
      id: 'ZG-24001',
      kind: JobKind.ride,
      status: JobStatus.completed,
      customerName: 'Hana Bekele',
      customerPhone: '+251911223344',
      pickup: demoPlaces[0],
      destination: demoPlaces[1],
      fareBirr: 185,
      commissionBirr: 28,
      payment: PaymentMethod.cash,
      createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      completedAt: now.subtract(const Duration(days: 1, hours: 2)),
      distanceKm: 7.1,
      minutes: 17,
      cashCollected: true,
    ),
    Job(
      id: 'FOOD-24002',
      kind: JobKind.food,
      status: JobStatus.completed,
      customerName: 'Abel Tesfaye',
      customerPhone: '+251912334455',
      pickup: const PlacePoint('Kategna Restaurant, Bole Atlas', 9.0040, 38.7840),
      destination: const PlacePoint('Bole Medhanealem, Apartment 3B', 8.9979, 38.7867),
      fareBirr: 59,
      commissionBirr: 9,
      payment: PaymentMethod.chapa,
      createdAt: now.subtract(const Duration(days: 2, hours: 5)),
      completedAt: now.subtract(const Duration(days: 2, hours: 4)),
      otp: '4821',
      items: const ['Beyaynetu x1', 'Shiro x1'],
      restaurantName: 'Kategna Restaurant',
      distanceKm: 3.2,
      minutes: 14,
    ),
    Job(
      id: 'PKG-24003',
      kind: JobKind.package,
      status: JobStatus.completed,
      customerName: 'Selam Mulugeta',
      customerPhone: '+251913445566',
      pickup: demoPlaces[3],
      destination: demoPlaces[5],
      fareBirr: 165,
      commissionBirr: 25,
      payment: PaymentMethod.cash,
      createdAt: now.subtract(const Duration(days: 3, hours: 2)),
      completedAt: now.subtract(const Duration(days: 3, hours: 1)),
      otp: '7395',
      items: const ['Documents envelope'],
      distanceKm: 5.8,
      minutes: 21,
      cashCollected: true,
    ),
    Job(
      id: 'ZG-24004',
      kind: JobKind.ride,
      status: JobStatus.completed,
      customerName: 'Tigist Hailu',
      customerPhone: '+251914556677',
      pickup: demoPlaces[6],
      destination: demoPlaces[4],
      fareBirr: 241,
      commissionBirr: 36,
      payment: PaymentMethod.chapa,
      createdAt: now.subtract(const Duration(days: 4, hours: 6)),
      completedAt: now.subtract(const Duration(days: 4, hours: 5)),
      distanceKm: 9.4,
      minutes: 26,
    ),
  ];
}

List<LedgerEntry> seedLedger() {
  final now = DateTime.now();
  return [
    LedgerEntry(
      id: 'LED-001',
      label: 'Opening prepaid credit',
      amountBirr: 505,
      date: now.subtract(const Duration(days: 6)),
    ),
    LedgerEntry(
      id: 'LED-002',
      label: 'Cash collected · ZG-24001',
      amountBirr: 185,
      date: now.subtract(const Duration(days: 1, hours: 2)),
      account: 'collection',
    ),
    LedgerEntry(
      id: 'LED-003',
      label: 'Commission · ZG-24001',
      amountBirr: -28,
      date: now.subtract(const Duration(days: 1, hours: 2)),
      account: 'commission',
    ),
    LedgerEntry(
      id: 'LED-004',
      label: 'Chapa earning · FOOD-24002',
      amountBirr: 50,
      date: now.subtract(const Duration(days: 2, hours: 4)),
      account: 'payable',
    ),
    LedgerEntry(
      id: 'LED-005',
      label: 'Commission · FOOD-24002',
      amountBirr: -9,
      date: now.subtract(const Duration(days: 2, hours: 4)),
      account: 'commission',
    ),
    LedgerEntry(
      id: 'LED-006',
      label: 'Cash collected · PKG-24003',
      amountBirr: 165,
      date: now.subtract(const Duration(days: 3, hours: 1)),
      account: 'collection',
    ),
    LedgerEntry(
      id: 'LED-007',
      label: 'Commission · PKG-24003',
      amountBirr: -25,
      date: now.subtract(const Duration(days: 3, hours: 1)),
      account: 'commission',
    ),
    LedgerEntry(
      id: 'LED-008',
      label: 'Chapa earning · ZG-24004',
      amountBirr: 205,
      date: now.subtract(const Duration(days: 4, hours: 5)),
      account: 'payable',
    ),
    LedgerEntry(
      id: 'LED-009',
      label: 'Commission · ZG-24004',
      amountBirr: -36,
      date: now.subtract(const Duration(days: 4, hours: 5)),
      account: 'commission',
    ),
  ];
}

List<RestaurantOrder> seedOrders() {
  final now = DateTime.now();
  return [
    RestaurantOrder(
      id: 'FOOD-1001',
      customerName: 'Meron Alemu',
      customerPhone: '+251911778899',
      address: 'Bole Atlas, Building 4, Apartment 2',
      lines: [
        OrderLine('Beyaynetu', 1, 280),
        OrderLine('Shiro', 1, 190),
      ],
      payment: PaymentMethod.cash,
      stage: OrderStage.submitted,
      createdAt: now.subtract(const Duration(minutes: 4)),
      otp: '6152',
      note: 'Please pack the shiro separately.',
    ),
    RestaurantOrder(
      id: 'FOOD-1002',
      customerName: 'Yohannes Kebede',
      customerPhone: '+251912889900',
      address: 'Bole Rwanda, Sunrise Tower, 8th floor',
      lines: [
        OrderLine('Special tibs', 2, 420),
        OrderLine('Macchiato', 2, 90),
      ],
      payment: PaymentMethod.chapa,
      stage: OrderStage.preparing,
      createdAt: now.subtract(const Duration(minutes: 18)),
      otp: '2748',
      courierName: 'Bereket Mekonnen',
    ),
    RestaurantOrder(
      id: 'FOOD-1003',
      customerName: 'Betelhem Fikru',
      customerPhone: '+251913990011',
      address: 'Kazanchis, UNECA Staff Housing',
      lines: [OrderLine('Doro wat', 1, 460)],
      payment: PaymentMethod.cash,
      stage: OrderStage.ready,
      createdAt: now.subtract(const Duration(minutes: 31)),
      otp: '8306',
      courierName: 'Bereket Mekonnen',
    ),
    RestaurantOrder(
      id: 'FOOD-1004',
      customerName: 'Nahom Assefa',
      customerPhone: '+251914001122',
      address: 'Sarbet, Adams Pavilion',
      lines: [
        OrderLine('Beyaynetu', 2, 280),
        OrderLine('Macchiato', 1, 90),
      ],
      payment: PaymentMethod.chapa,
      stage: OrderStage.delivered,
      createdAt: now.subtract(const Duration(hours: 2)),
      otp: '1934',
      courierName: 'Bereket Mekonnen',
    ),
    RestaurantOrder(
      id: 'FOOD-1005',
      customerName: 'Rahel Getachew',
      customerPhone: '+251915112233',
      address: 'Meskel Square, Addis Ababa',
      lines: [OrderLine('Special tibs', 1, 420)],
      payment: PaymentMethod.cash,
      stage: OrderStage.delivered,
      createdAt: now.subtract(const Duration(days: 1, hours: 1)),
      otp: '5027',
      courierName: 'Bereket Mekonnen',
    ),
  ];
}

List<LedgerEntry> seedRestaurantLedger() {
  final now = DateTime.now();
  return [
    LedgerEntry(
      id: 'RLED-001',
      label: 'Order FOOD-1004 · Chapa',
      amountBirr: 552,
      date: now.subtract(const Duration(hours: 2)),
      account: 'restaurant',
    ),
    LedgerEntry(
      id: 'RLED-002',
      label: 'Commission · FOOD-1004',
      amountBirr: -98,
      date: now.subtract(const Duration(hours: 2)),
      account: 'commission',
    ),
    LedgerEntry(
      id: 'RLED-003',
      label: 'Order FOOD-1005 · Cash',
      amountBirr: 357,
      date: now.subtract(const Duration(days: 1, hours: 1)),
      account: 'restaurant',
    ),
    LedgerEntry(
      id: 'RLED-004',
      label: 'Commission · FOOD-1005',
      amountBirr: -63,
      date: now.subtract(const Duration(days: 1, hours: 1)),
      account: 'commission',
    ),
    LedgerEntry(
      id: 'RLED-005',
      label: 'Order FOOD-0997 · Cash',
      amountBirr: 646,
      date: now.subtract(const Duration(days: 2, hours: 4)),
      account: 'restaurant',
    ),
    LedgerEntry(
      id: 'RLED-006',
      label: 'Commission · FOOD-0997',
      amountBirr: -114,
      date: now.subtract(const Duration(days: 2, hours: 4)),
      account: 'commission',
    ),
  ];
}
