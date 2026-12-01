import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/models/pro_models.dart';
import 'core/state/pro_store.dart';
import 'core/theme/pro_colors.dart';
import 'core/theme/pro_theme.dart';
import 'screens/driver/driver_shell.dart';
import 'screens/onboarding/application_flow.dart';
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
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const RoleChooserScreen(),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProColors.primary,
      body: Stack(
        children: [
          Positioned(
            right: -90,
            top: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .06),
              ),
            ),
          ),
          Positioned(
            left: -110,
            bottom: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ProColors.emerald.withValues(alpha: .30),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 40,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: const ProLogo(height: 44),
                ),
                const SizedBox(height: 26),
                const Text(
                  'PARTNER WORKSPACES',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Drive. Serve. Earn.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white.withValues(alpha: .9),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Text(
              'ZemenGo · Addis Ababa',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .55),
                fontSize: 11,
                letterSpacing: .4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoleChooserScreen extends StatelessWidget {
  const RoleChooserScreen({super.key});

  void _open(BuildContext context, PartnerRole role) {
    ProStore.instance.setRole(role);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => role == PartnerRole.driver
            ? const DriverShell()
            : const RestaurantShell(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final app = store.application;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 34),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [ProColors.primary, ProColors.primaryDark],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ProLogo(light: true, height: 34),
                    const SizedBox(height: 26),
                    const Text(
                      'Your partner\nworkspace.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Drive with ZemenGo or run your restaurant. '
                      'One app, two focused workspaces.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .78),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeaderChip(
                          icon: Icons.science_outlined,
                          label: 'Demo workspace',
                        ),
                        _HeaderChip(
                          icon: Icons.phonelink_lock_outlined,
                          label: 'Data stays on this device',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose a workspace',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _RoleCard(
                    role: PartnerRole.driver,
                    title: 'Driver',
                    subtitle:
                        'Rides, food and package jobs with live earnings.',
                    name: store.driver.name,
                    initials: store.driver.initials,
                    meta:
                        '${store.driver.vehicle.label} · ${store.driver.plate}',
                    status: store.driver.status,
                    icon: Icons.two_wheeler_rounded,
                    onOpen: () => _open(context, PartnerRole.driver),
                    onApply: () => _apply(context, PartnerRole.driver),
                  ),
                  const SizedBox(height: 12),
                  _RoleCard(
                    role: PartnerRole.restaurant,
                    title: 'Restaurant',
                    subtitle:
                        'Orders, menu, opening hours and earnings statements.',
                    name: store.restaurant.name,
                    initials: store.restaurant.initials,
                    meta:
                        '${store.restaurant.category} · ${store.restaurant.area}',
                    status: store.restaurant.status,
                    icon: Icons.restaurant_rounded,
                    onOpen: () => _open(context, PartnerRole.restaurant),
                    onApply: () => _apply(context, PartnerRole.restaurant),
                  ),
                  if (app != null) ...[
                    const SizedBox(height: 16),
                    ProCard(
                      color: ProColors.primarySoft,
                      border: false,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ApplicationStatusScreen(application: app),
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
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  app.status.label,
                                  style: const TextStyle(
                                    fontSize: 11,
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
                      'Independent demo · no live payments or SMS',
                      style: TextStyle(fontSize: 10, color: ProColors.muted),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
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
      if (existing.role == role && (editable || inReview ||
          existing.status == PartnerStatus.approved)) {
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

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: .16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: Colors.white.withValues(alpha: .85)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .85),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.title,
    required this.subtitle,
    required this.name,
    required this.initials,
    required this.meta,
    required this.status,
    required this.icon,
    required this.onOpen,
    required this.onApply,
  });

  final PartnerRole role;
  final String title;
  final String subtitle;
  final String name;
  final String initials;
  final String meta;
  final PartnerStatus status;
  final IconData icon;
  final VoidCallback onOpen;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final accent =
        role == PartnerRole.driver ? ProColors.emerald : ProColors.primary;
    final soft =
        role == PartnerRole.driver ? ProColors.emeraldSoft : ProColors.primarySoft;
    return ProCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: accent, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ProPill(
                          status.label,
                          color: status.canWork
                              ? ProColors.emerald
                              : ProColors.amber,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: ProColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: ProColors.muted),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ProColors.canvas,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ProAvatar(
                  initials,
                  size: 32,
                  color: accent,
                  background: soft,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: ProColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onApply,
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'New application',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
