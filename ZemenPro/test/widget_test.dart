import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemen_pro/core/state/pro_store.dart';
import 'package:zemen_pro/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Zemen Pro opens on the workspace chooser', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ProStore.instance.init();

    await tester.pumpWidget(const ZemenProApp());
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Choose a workspace'), findsOneWidget);
    expect(find.text('Driver'), findsWidgets);
    expect(find.text('Restaurant'), findsWidgets);
    expect(find.text('Demo workspace'), findsOneWidget);
  });
}
