import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemen_pro/core/models/pro_models.dart';
import 'package:zemen_pro/core/state/pro_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProStore.instance.resetAll();
  });

  test('driver ride moves through the full lifecycle and settles money', () async {
    final store = ProStore.instance;
    await store.setOnline(true);
    expect(store.driver.online, isTrue);

    final startCredit = store.driver.creditBirr;
    // The first simulated offer is Chapa; decline it so this test exercises
    // the cash settlement path.
    final chapaOffer = store.simulateIncoming(kind: JobKind.ride);
    await store.declineJob(chapaOffer.id);
    final job = store.simulateIncoming(kind: JobKind.ride);
    expect(job.payment, PaymentMethod.cash);
    expect(job.status, JobStatus.offered);
    expect(store.activeJob?.id, job.id);

    await store.acceptJob(job.id);
    await store.advanceJob(job.id);
    await store.advanceJob(job.id);
    expect(store.activeJob?.status, JobStatus.inProgress);

    final done = await store.completeJob(job.id, cashCollected: true);
    expect(done, isTrue);
    expect(store.activeJob, isNull);
    expect(store.driver.creditBirr, startCredit - job.commissionBirr);
    expect(store.driver.trips, 143);
  });

  test('Chapa commission is withheld from payout, not prepaid credit', () async {
    final store = ProStore.instance;
    await store.setOnline(true);
    final startCredit = store.driver.creditBirr;
    final startPayable = store.payableBirr;

    final job = store.simulateIncoming(kind: JobKind.ride);
    expect(job.payment, PaymentMethod.chapa);

    await store.acceptJob(job.id);
    await store.advanceJob(job.id);
    await store.advanceJob(job.id);
    expect(await store.completeJob(job.id), isTrue);

    expect(store.driver.creditBirr, startCredit);
    expect(store.payableBirr, startPayable + job.netBirr);
    expect(job.cashCollected, isFalse);
  });

  test('seed ledger agrees with the seeded job settlements', () {
    final store = ProStore.instance;
    for (final job in store.completedJobs) {
      final commission = store.ledger.where(
        (e) => e.account == 'commission' && e.label.endsWith(job.id),
      );
      expect(
        commission.fold(0, (sum, e) => sum + e.amountBirr),
        -job.commissionBirr,
        reason: 'commission entry for ${job.id}',
      );
      if (job.payment == PaymentMethod.chapa) {
        final payable = store.ledger.where(
          (e) => e.account == 'payable' && e.label.endsWith(job.id),
        );
        expect(
          payable.fold(0, (sum, e) => sum + e.amountBirr),
          job.netBirr,
          reason: 'payable entry for ${job.id} is net of commission',
        );
      }
    }
    expect(
      store.payableBirr,
      store.completedJobs
          .where((j) => j.payment == PaymentMethod.chapa)
          .fold(0, (sum, j) => sum + j.netBirr),
    );
    for (final order in store.deliveredOrders) {
      final commission =
          (order.subtotalBirr * store.restaurant.commissionPercent / 100)
              .round();
      final netEntry = store.restaurantLedger.where(
        (e) => e.account == 'restaurant' && e.label.contains(order.id),
      );
      expect(
        netEntry.fold(0, (sum, e) => sum + e.amountBirr),
        order.subtotalBirr - commission,
        reason: 'restaurant earning for ${order.id}',
      );
      final commissionEntry = store.restaurantLedger.where(
        (e) => e.account == 'commission' && e.label.endsWith(order.id),
      );
      expect(
        commissionEntry.fold(0, (sum, e) => sum + e.amountBirr),
        -commission,
        reason: 'restaurant commission for ${order.id}',
      );
    }
  });

  test('food delivery requires the four digit code', () async {
    final store = ProStore.instance;
    await store.setOnline(true);
    final job = store.simulateIncoming(kind: JobKind.food);
    await store.acceptJob(job.id);
    await store.advanceJob(job.id);
    await store.advanceJob(job.id);

    expect(await store.completeJob(job.id, otp: '0000'), isFalse);
    expect(await store.completeJob(job.id, otp: job.otp), isTrue);
    expect(job.status, JobStatus.completed);
  });

  test('restaurant order board reaches delivered and records the statement', () async {
    final store = ProStore.instance;
    final before = store.restaurantWeekNet;
    final order = store.simulateOrder();
    expect(order.stage, OrderStage.submitted);

    await store.acceptOrder(order.id);
    expect(order.stage, OrderStage.accepted);
    await store.startPreparing(order.id);
    expect(order.stage, OrderStage.preparing);
    await store.markReady(order.id);
    expect(order.stage, OrderStage.ready);
    await store.advanceCourier(order.id);
    expect(order.stage, OrderStage.collected);
    await store.advanceCourier(order.id);
    expect(order.stage, OrderStage.delivered);

    expect(store.restaurantWeekNet, greaterThan(before));
    expect(store.restaurantLedger.first.amountBirr, greaterThan(0));
  });

  test('restaurant cannot receive orders while every dish is paused', () async {
    final store = ProStore.instance;
    for (final item in store.restaurant.menu) {
      item.available = false;
    }
    expect(() => store.simulateOrder(), throwsStateError);

    store.restaurant.menu.first.available = true;
    final order = store.simulateOrder();
    expect(order.lines, isNotEmpty);
    expect(order.subtotalBirr, greaterThan(0));
  });

  test('bike partners cannot receive rides', () async {
    final store = ProStore.instance;
    store.driver.vehicle = VehicleKind.motorbike;
    store.driver.services = VehicleKind.motorbike.services;
    await store.setOnline(true);

    final job = store.simulateIncoming();
    expect(job.kind, isNot(JobKind.ride));
    expect(
      () => store.simulateIncoming(kind: JobKind.ride),
      throwsStateError,
    );
  });

  test('application submission requires every document', () async {
    final store = ProStore.instance;
    final app = store.startApplication(PartnerRole.driver);
    app.name = 'Test Partner';
    app.phone = '0911000000';
    app.area = 'Bole';
    expect(app.canSubmit, isFalse);

    for (final doc in app.documents) {
      doc.state = DocumentState.valid;
    }
    expect(app.canSubmit, isTrue);
    await store.submitApplication();
    expect(store.application?.status, PartnerStatus.submitted);
  });

  test('application review can request corrections and be resubmitted', () async {
    final store = ProStore.instance;
    final app = store.startApplication(PartnerRole.driver);
    app.name = 'Test Partner';
    app.phone = '0911000000';
    app.area = 'Bole';
    for (final doc in app.documents) {
      doc.state = DocumentState.valid;
    }
    await store.submitApplication();
    await store.decideApplication(PartnerStatus.secondReview);
    expect(store.application?.status, PartnerStatus.secondReview);

    await store.decideApplication(PartnerStatus.corrections);
    expect(store.application?.status, PartnerStatus.corrections);
    expect(store.application?.canSubmit, isTrue);

    await store.submitApplication();
    expect(store.application?.status, PartnerStatus.submitted);
    await store.decideApplication(PartnerStatus.approved);
    expect(store.application?.status, PartnerStatus.approved);

    // A decided application cannot be silently reopened by the demo control.
    await store.decideApplication(PartnerStatus.corrections);
    expect(store.application?.status, PartnerStatus.approved);
  });

  test('expired documents block application submission', () async {
    final store = ProStore.instance;
    final app = store.startApplication(PartnerRole.restaurant);
    app.name = 'Test Restaurant';
    app.phone = '0911000001';
    app.area = 'Kazanchis';
    for (final doc in app.documents) {
      doc.state = DocumentState.valid;
    }
    app.documents.first.state = DocumentState.expired;
    expect(app.canSubmit, isFalse);

    await store.submitApplication();
    expect(store.application?.status, PartnerStatus.draft);
  });

  test('seeded driver has today activity and vehicle switching enforces services', () async {
    final store = ProStore.instance;
    expect(store.todayNetBirr, greaterThan(0));
    expect(store.weekNetBirr, greaterThan(0));

    await store.selectDriverVehicle(VehicleKind.bicycle);
    expect(store.driver.vehicle, VehicleKind.bicycle);
    expect(store.driver.services, {JobKind.food, JobKind.package});

    await store.selectDriverVehicle(VehicleKind.car);
    expect(store.driver.services, {JobKind.ride, JobKind.food, JobKind.package});
  });

  test('completeLogin and signOut persist session without erasing profiles', () async {
    final store = ProStore.instance;
    await store.completeLogin(
      role: PartnerRole.restaurant,
      phone: '+251911234567',
      profileName: 'Kategna Restaurant',
      detailLine: 'Dawit Tadesse',
    );
    expect(store.signedIn, isTrue);
    expect(store.lastRole, PartnerRole.restaurant);

    await store.signOut();
    expect(store.signedIn, isFalse);
    expect(store.restaurant.name, 'Kategna Restaurant');
  });
}
