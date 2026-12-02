import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemen_pro/core/models/pro_models.dart';
import 'package:zemen_pro/core/state/pro_store.dart';
import 'package:zemen_pro/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Zemen Pro walks Splash -> Onboarding -> Role/Vehicle -> Phone -> OTP -> Profile -> Workspace',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      await ProStore.instance.resetAll();

      await tester.pumpWidget(const ZemenProApp());
      expect(find.text('Powered by SMS Technologies'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pumpAndSettle();

      // Onboarding carousel
      expect(find.text('PARTNER WORKSPACE'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Role & Vehicle chooser
      expect(find.text('How do you partner with us?'), findsOneWidget);
      await tester.tap(find.text('Motorbike'));
      await tester.pumpAndSettle();
      expect(ProStore.instance.driver.vehicle, VehicleKind.motorbike);
      expect(ProStore.instance.driver.services, {JobKind.food, JobKind.package});

      final driverBtn = find.text('Continue as Motorbike driver');
      await tester.scrollUntilVisible(
        driverBtn,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(driverBtn);
      await tester.pumpAndSettle();

      // Phone login
      expect(find.text('Welcome to Zemen Pro'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // OTP screen with one-tap Fill 8429
      expect(find.text('One step closer'), findsOneWidget);
      await tester.tap(find.text('Fill 8429'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verify & Continue'));
      await tester.pumpAndSettle();

      // Profile setup screen is shown (not skipped)
      expect(find.text('Confirm your driver profile'), findsOneWidget);
      final enterBtn = find.text('Enter Driver workspace');
      await tester.scrollUntilVisible(
        enterBtn,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(enterBtn);
      await tester.pumpAndSettle();

      expect(ProStore.instance.signedIn, isTrue);
      expect(find.text('Prepaid credit'), findsOneWidget);
    },
  );

  testWidgets('Signed-in session skips onboarding after splash', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await ProStore.instance.resetAll();
    await ProStore.instance.completeLogin(
      role: PartnerRole.driver,
      phone: '+251911234567',
      profileName: 'Bereket Mekonnen',
    );

    await tester.pumpWidget(const ZemenProApp());
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose a workspace'), findsOneWidget);
    expect(find.text('Open Driver (Car)'), findsOneWidget);
    expect(find.text('Open Restaurant workspace'), findsOneWidget);
  });
}
