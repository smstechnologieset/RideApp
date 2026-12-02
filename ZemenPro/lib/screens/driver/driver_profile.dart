import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import '../onboarding/pro_onboarding_screen.dart';
import 'driver_shell.dart';

class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key});

  Future<void> _reset(BuildContext context, ProStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This clears all local jobs, ledger entries, applications and menu '
          'changes, then restores the original sample dataset.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: ProColors.danger),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await store.resetAll();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const ProOnboardingScreen()),
      (_) => false,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          backgroundColor: ProColors.ink,
          content: Text('Demo data restored.'),
        ),
      );
  }

  Future<void> _signOut(BuildContext context, ProStore store) async {
    await store.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const RoleChooserScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final driver = store.driver;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const DriverHeader(),
          const ProPageHeader(
            title: 'Profile',
            subtitle: 'Partner account, documents and workspace settings.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: const ProPhoto(
                      'assets/images/people/driver.webp',
                      width: 60,
                      height: 60,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${driver.id} · ${driver.phone}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: ProColors.muted,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            ProPill(
                              driver.status.label,
                              color: driver.approved
                                  ? ProColors.emerald
                                  : ProColors.amber,
                              dense: true,
                            ),
                            const SizedBox(width: 6),
                            ProPill(
                              '${driver.rating} ★ · ${driver.trips} jobs',
                              color: ProColors.primary,
                              dense: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              onTap: () => _showStatus(context, driver),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: driver.approved
                          ? ProColors.emeraldSoft
                          : ProColors.amber.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      driver.approved
                          ? Icons.verified_rounded
                          : Icons.hourglass_top_rounded,
                      color: driver.approved
                          ? ProColors.emerald
                          : ProColors.amber,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Application & compliance',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          driver.documentsValid
                              ? 'Approved · all documents valid'
                              : 'Documents need attention',
                          style: const TextStyle(
                            fontSize: 10,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: ProColors.muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Vehicle'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      driver.vehicle.asset,
                      width: 74,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 74,
                        height: 54,
                        color: ProColors.canvas,
                        child: const Icon(Icons.directions_car_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver.model,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${driver.colour} · ${driver.plate}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: ProColors.muted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        ProPill(
                          driver.vehicle.hint,
                          color: ProColors.primary,
                          dense: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Documents'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Column(
                children: driver.documents
                    .map((d) => DocumentRow(d))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Support & workspace'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _actionTile(
                    context,
                    Icons.support_agent_rounded,
                    'Partner support',
                    'Talk to the ZemenGo team',
                    () => proSnack(
                      context,
                      'Support chat is simulated in this demo.',
                    ),
                  ),
                  _actionTile(
                    context,
                    Icons.shield_outlined,
                    'Safety centre',
                    'Emergency and trip safety tools',
                    () => proSnack(
                      context,
                      'Safety tools are simulated in this demo.',
                    ),
                  ),
                  _actionTile(
                    context,
                    Icons.swap_horiz_rounded,
                    'Switch workspace',
                    'Driver, vehicle type or restaurant',
                    () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => const RoleChooserScreen(),
                      ),
                      (_) => false,
                    ),
                  ),
                  _actionTile(
                    context,
                    Icons.logout_rounded,
                    'Sign out',
                    'Replay role & OTP sign-in',
                    () => _signOut(context, store),
                  ),
                  _actionTile(
                    context,
                    Icons.restart_alt_rounded,
                    'Reset demo data',
                    'Restore the original sample dataset',
                    () => _reset(context, store),
                    danger: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const ProVersionLabel(),
        ],
      ),
    );
  }

  Widget _actionTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool danger = false,
  }) =>
      ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          size: 20,
          color: danger ? ProColors.danger : ProColors.primary,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: danger ? ProColors.danger : ProColors.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 10, color: ProColors.muted),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: ProColors.muted,
        ),
      );

  void _showStatus(BuildContext context, DriverProfile driver) {
    showProSheet<void>(
      context,
      title: 'Application status',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProPill(
                driver.status.label,
                color: driver.approved ? ProColors.emerald : ProColors.amber,
              ),
              const Spacer(),
              Text(
                driver.id,
                style: const TextStyle(
                  fontSize: 10,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            driver.approved
                ? 'Your driver application is approved. All eight required '
                    'documents are valid and your vehicle passed inspection.'
                : 'Your application is being reviewed. Keep your documents '
                    'valid to stay eligible for work.',
            style: const TextStyle(
              fontSize: 12,
              height: 1.55,
              color: ProColors.muted,
            ),
          ),
          const SizedBox(height: 14),
          ...driver.documents.map((d) => DocumentRow(d)),
          const SizedBox(height: 8),
          const Text(
            'Expired documents pause new work until they are replaced.',
            style: TextStyle(fontSize: 10, color: ProColors.muted),
          ),
        ],
      ),
    );
  }
}
