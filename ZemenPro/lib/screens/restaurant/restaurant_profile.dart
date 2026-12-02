import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import '../onboarding/pro_onboarding_screen.dart';
import 'restaurant_shell.dart';

class RestaurantProfileScreen extends StatelessWidget {
  const RestaurantProfileScreen({super.key});

  Future<void> _reset(BuildContext context, ProStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This clears all local orders, menu changes, ledger entries and '
          'applications, then restores the original sample dataset.',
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
    final restaurant = store.restaurant;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const RestaurantHeader(),
          const ProPageHeader(
            title: 'Profile',
            subtitle: 'Restaurant account, documents and settings.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: const ProPhoto(
                      'assets/images/food/restaurant_front.jpg',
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
                          restaurant.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${restaurant.id} · ${restaurant.owner}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: ProColors.muted,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            ProPill(
                              restaurant.status.label,
                              color: restaurant.approved
                                  ? ProColors.emerald
                                  : ProColors.amber,
                              dense: true,
                            ),
                            const SizedBox(width: 6),
                            ProPill(
                              '${restaurant.rating} ★',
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
              onTap: () => _showStatus(context, restaurant),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: restaurant.approved
                          ? ProColors.emeraldSoft
                          : ProColors.amber.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      restaurant.approved
                          ? Icons.verified_rounded
                          : Icons.hourglass_top_rounded,
                      color: restaurant.approved
                          ? ProColors.emerald
                          : ProColors.amber,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Application & documents',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Business licence, TIN, food safety and more',
                          style: TextStyle(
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
                    'Restaurant support',
                    'Menu, orders and payout help',
                    () => proSnack(
                      context,
                      'Support chat is simulated in this demo.',
                    ),
                  ),
                  _actionTile(
                    context,
                    Icons.description_outlined,
                    'Commercial terms',
                    'Commission, delivery fees and payouts',
                    () => _showTerms(context, restaurant),
                  ),
                  _actionTile(
                    context,
                    Icons.swap_horiz_rounded,
                    'Switch workspace',
                    'Driver or restaurant',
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

  void _showStatus(BuildContext context, RestaurantProfile restaurant) {
    showProSheet<void>(
      context,
      title: 'Restaurant application',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProPill(
                restaurant.status.label,
                color: restaurant.approved
                    ? ProColors.emerald
                    : ProColors.amber,
              ),
              const Spacer(),
              Text(
                restaurant.id,
                style: const TextStyle(
                  fontSize: 10,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Restaurant partners need a valid business licence, TIN, owner ID, '
            'food safety certificate, premises photos and payment details. '
            'The ZemenGo team reviews every document before the store goes live.',
            style: TextStyle(
              fontSize: 12,
              height: 1.55,
              color: ProColors.muted,
            ),
          ),
          const SizedBox(height: 14),
          ...defaultRestaurantDocuments().map((d) => DocumentRow(d)),
          const SizedBox(height: 10),
          const Text(
            'In this demo the sample restaurant is approved and all documents '
            'are shown as valid.',
            style: TextStyle(fontSize: 10, color: ProColors.muted),
          ),
        ],
      ),
    );
  }

  void _showTerms(BuildContext context, RestaurantProfile restaurant) {
    showProSheet<void>(
      context,
      title: 'Commercial terms',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _term('Commission', '${restaurant.commissionPercent}% of the food subtotal.'),
          _term('Delivery fee', 'Set by ZemenGo and paid to the courier, not the restaurant.'),
          _term('Settlement', 'Finance reconciles delivered orders and pays out the net amount.'),
          _term('Cancellations', 'Orders cancelled before preparation are not charged commission.'),
          _term('Tax', 'Partners are responsible for their own tax reporting.'),
        ],
      ),
    );
  }

  Widget _term(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: ProColors.muted,
              ),
            ),
          ],
        ),
      );
}
