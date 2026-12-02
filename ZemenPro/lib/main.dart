import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/models/pro_models.dart';
import 'core/state/pro_store.dart';
import 'core/theme/pro_colors.dart';
import 'core/theme/pro_theme.dart';
import 'screens/driver/driver_shell.dart';
import 'screens/onboarding/application_flow.dart';
import 'screens/onboarding/pro_onboarding_screen.dart';
import 'screens/onboarding/pro_phone_login_screen.dart';
import 'screens/onboarding/pro_splash_screen.dart';
import 'screens/restaurant/restaurant_shell.dart';
import 'widgets/pro_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProStore.instance.init();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const ZemenProApp());
}

class ProScope extends InheritedNotifier<ProStore> {
  const ProScope({super.key, required ProStore store, required super.child})
      : super(notifier: store);

  static ProStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProScope>();
    assert(scope != null, 'ProScope is missing above this context');
    return scope!.notifier!;
  }
}

class ZemenProApp extends StatelessWidget {
  const ZemenProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProScope(
      store: ProStore.instance,
      child: MaterialApp(
        title: 'Zemen Pro',
        debugShowCheckedModeBanner: false,
        theme: ProTheme.light,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: ProColors.surface,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: child!,
        ),
        home: const ProSplashScreen(),
      ),
    );
  }
}

class RoleChooserScreen extends StatefulWidget {
  const RoleChooserScreen({super.key});

  @override
  State<RoleChooserScreen> createState() => _RoleChooserScreenState();
}

class _RoleChooserScreenState extends State<RoleChooserScreen> {
  late PartnerRole _selectedRole;
  late VehicleKind _selectedVehicle;

  @override
  void initState() {
    super.initState();
    final store = ProStore.instance;
    _selectedRole = store.lastRole ?? PartnerRole.driver;
    _selectedVehicle = store.driver.vehicle;
  }

  Future<void> _selectVehicle(VehicleKind kind) async {
    setState(() => _selectedVehicle = kind);
    await ProStore.instance.selectDriverVehicle(kind);
  }

  Future<void> _continueRole(BuildContext context, PartnerRole role) async {
    final store = ProStore.instance;
    if (role == PartnerRole.driver) {
      await store.selectDriverVehicle(_selectedVehicle);
    }
    if (!context.mounted) return;

    if (store.signedIn) {
      store.setRole(role);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => role == PartnerRole.driver
              ? const DriverShell()
              : const RestaurantShell(),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProPhoneLoginScreen(
          role: role,
          vehicle: _selectedVehicle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final app = store.application;
    final signedIn = store.signedIn;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Row(
              children: [
                const ProBrandLogo(size: 42),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'ZemenGo',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.7,
                            ),
                          ),
                          const SizedBox(width: 6),
                          ProPill(
                            'PRO',
                            color: ProColors.emerald,
                            background: ProColors.emeraldSoft,
                            dense: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Partner workspaces · Addis Ababa',
                        style: TextStyle(
                          fontSize: 12,
                          color: ProColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Replay intro',
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProOnboardingScreen(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.slideshow_rounded,
                    color: ProColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              signedIn ? 'Choose a workspace' : 'How do you partner with us?',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -.6,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              signedIn
                  ? 'Open your Driver or Restaurant workspace, switch vehicle type or start a new application.'
                  : 'Select Driver or Restaurant first, then continue with mobile sign-in.',
              style: const TextStyle(
                fontSize: 13.5,
                color: ProColors.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            ProDemoNotice(
              text: signedIn
                  ? 'Signed in as ${store.sessionPhone} · Demo data stays on this device.'
                  : 'Demo workspace · Choose your role and vehicle before OTP sign-in (8429).',
            ),
            const SizedBox(height: 18),
            _DriverRoleCard(
              selected: _selectedRole == PartnerRole.driver,
              signedIn: signedIn,
              driver: store.driver,
              selectedVehicle: _selectedVehicle,
              onSelectRole: () => setState(() => _selectedRole = PartnerRole.driver),
              onSelectVehicle: _selectVehicle,
              onContinue: () => _continueRole(context, PartnerRole.driver),
              onApply: () => _apply(context, PartnerRole.driver),
            ),
            const SizedBox(height: 14),
            _RestaurantRoleCard(
              selected: _selectedRole == PartnerRole.restaurant,
              signedIn: signedIn,
              restaurant: store.restaurant,
              onSelectRole: () =>
                  setState(() => _selectedRole = PartnerRole.restaurant),
              onContinue: () => _continueRole(context, PartnerRole.restaurant),
              onApply: () => _apply(context, PartnerRole.restaurant),
            ),
            if (app != null) ...[
              const SizedBox(height: 16),
              ProCard(
                color: ProColors.primarySoft,
                border: false,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ApplicationStatusScreen(application: app),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      color: ProColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${app.role.label} application',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            app.status.label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: ProColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: ProColors.muted,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Independent local demo · no live payments or SMS',
                style: TextStyle(fontSize: 11, color: ProColors.outline),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply(BuildContext context, PartnerRole role) async {
    final store = ProStore.instance;
    final existing = store.application;
    if (existing != null) {
      final editable = existing.status == PartnerStatus.draft ||
          existing.status == PartnerStatus.corrections;
      final inReview = existing.status == PartnerStatus.submitted ||
          existing.status == PartnerStatus.secondReview;
      if (existing.role == role &&
          (editable || inReview || existing.status == PartnerStatus.approved)) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => editable
                ? ApplicationFlowScreen(role: role)
                : ApplicationStatusScreen(application: existing),
          ),
        );
        return;
      }
      if (inReview) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ApplicationStatusScreen(application: existing),
          ),
        );
        return;
      }
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new application?'),
          content: Text(
            'You already have a ${existing.role.label.toLowerCase()} '
            'application (${existing.status.label.toLowerCase()}). '
            'Starting this ${role.label.toLowerCase()} application will '
            'replace it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep current'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: ProColors.danger),
              child: const Text('Start new'),
            ),
          ],
        ),
      );
      if (replace != true || !context.mounted) return;
    }
    store.startApplication(role);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationFlowScreen(role: role),
      ),
    );
  }
}

class _DriverRoleCard extends StatelessWidget {
  const _DriverRoleCard({
    required this.selected,
    required this.signedIn,
    required this.driver,
    required this.selectedVehicle,
    required this.onSelectRole,
    required this.onSelectVehicle,
    required this.onContinue,
    required this.onApply,
  });

  final bool selected;
  final bool signedIn;
  final DriverProfile driver;
  final VehicleKind selectedVehicle;
  final VoidCallback onSelectRole;
  final ValueChanged<VehicleKind> onSelectVehicle;
  final VoidCallback onContinue;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? ProColors.primary : const Color(0x14000000),
          width: selected ? 1.6 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: onSelectRole,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: const ProPhoto(
                      'assets/images/people/driver.webp',
                      width: 56,
                      height: 56,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Driver',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ProPill(
                              driver.status.label,
                              color: driver.status.canWork
                                  ? ProColors.emerald
                                  : ProColors.amber,
                              dense: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${driver.name} · ${driver.id} · ${birr(driver.creditBirr)} credit',
                          style: const TextStyle(
                            fontSize: 12,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? ProColors.primary : ProColors.outline,
                  ),
                ],
              ),
              if (selected || signedIn) ...[
                const SizedBox(height: 14),
                const Text(
                  'SELECT VEHICLE TYPE',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                    color: ProColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                for (final kind in VehicleKind.values) ...[
                  _VehicleTile(
                    kind: kind,
                    selected: selectedVehicle == kind,
                    onTap: () {
                      onSelectRole();
                      onSelectVehicle(kind);
                    },
                  ),
                  if (kind != VehicleKind.values.last)
                    const SizedBox(height: 8),
                ],
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: onContinue,
                  icon: Icon(
                    signedIn
                        ? Icons.arrow_forward_rounded
                        : Icons.phone_android_rounded,
                    size: 18,
                  ),
                  label: Text(
                    signedIn
                        ? 'Open Driver (${selectedVehicle.label})'
                        : 'Continue as ${selectedVehicle.label} driver',
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onApply,
                  style: TextButton.styleFrom(
                    foregroundColor: ProColors.primary,
                    minimumSize: const Size(0, 34),
                  ),
                  child: const Text(
                    'New driver application',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final VehicleKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasRides = kind == VehicleKind.car;
    return Material(
      color: selected ? ProColors.primarySoft : ProColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? ProColors.primary : Colors.transparent,
              width: 1.4,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ProPhoto(
                  kind.asset,
                  width: 64,
                  height: 46,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasRides
                          ? 'Ride hailing · Food · Package'
                          : 'Food & Package delivery only',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: hasRides ? ProColors.emerald : ProColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                size: 20,
                color: selected ? ProColors.primary : ProColors.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantRoleCard extends StatelessWidget {
  const _RestaurantRoleCard({
    required this.selected,
    required this.signedIn,
    required this.restaurant,
    required this.onSelectRole,
    required this.onContinue,
    required this.onApply,
  });

  final bool selected;
  final bool signedIn;
  final RestaurantProfile restaurant;
  final VoidCallback onSelectRole;
  final VoidCallback onContinue;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? ProColors.primary : const Color(0x14000000),
          width: selected ? 1.6 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: onSelectRole,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: const ProPhoto(
                  'assets/images/food/restaurant_front.jpg',
                  width: double.infinity,
                  height: 118,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Restaurant',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ProPill(
                              restaurant.status.label,
                              color: restaurant.status.canWork
                                  ? ProColors.emerald
                                  : ProColors.amber,
                              dense: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${restaurant.name} · ${restaurant.area}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: ProColors.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Orders, menu, store hours & weekly earnings',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? ProColors.primary : ProColors.outline,
                  ),
                ],
              ),
              if (selected || signedIn) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: onContinue,
                  icon: Icon(
                    signedIn
                        ? Icons.arrow_forward_rounded
                        : Icons.phone_android_rounded,
                    size: 18,
                  ),
                  label: Text(
                    signedIn
                        ? 'Open Restaurant workspace'
                        : 'Continue as Restaurant partner',
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onApply,
                  style: TextButton.styleFrom(
                    foregroundColor: ProColors.primary,
                    minimumSize: const Size(0, 34),
                  ),
                  child: const Text(
                    'New restaurant application',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
