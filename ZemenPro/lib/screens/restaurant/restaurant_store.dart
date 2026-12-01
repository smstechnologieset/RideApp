import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'restaurant_shell.dart';

class RestaurantStoreScreen extends StatelessWidget {
  const RestaurantStoreScreen({super.key});

  TimeOfDay _parse(String value) {
    final parts = value.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
  }

  String _format(TimeOfDay value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  Future<void> _pickHours(BuildContext context, ProStore store, bool open) async {
    final current = _parse(open ? store.restaurant.opening : store.restaurant.closing);
    final value = await showTimePicker(context: context, initialTime: current);
    if (value == null) return;
    if (open) {
      await store.setHours(_format(value), store.restaurant.closing);
    } else {
      await store.setHours(store.restaurant.opening, _format(value));
    }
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
            title: 'Store',
            subtitle: 'Availability, hours and kitchen settings.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: restaurant.open
                    ? const LinearGradient(
                        colors: [ProColors.emerald, Color(0xFF005539)],
                      )
                    : null,
                color: restaurant.open ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: restaurant.open ? ProColors.emerald : ProColors.line,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: restaurant.open
                          ? Colors.white.withValues(alpha: .16)
                          : ProColors.canvas,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      restaurant.open
                          ? Icons.storefront_rounded
                          : Icons.store_mall_directory_outlined,
                      color: restaurant.open ? Colors.white : ProColors.muted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          restaurant.open
                              ? 'Accepting orders'
                              : 'Restaurant is closed',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color:
                                restaurant.open ? Colors.white : ProColors.ink,
                          ),
                        ),
                        Text(
                          restaurant.open
                              ? 'Customers can order until ${restaurant.closing}.'
                              : 'You will not receive new orders.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: restaurant.open
                                ? Colors.white.withValues(alpha: .8)
                                : ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: restaurant.open,
                    activeThumbColor: ProColors.emerald,
                    activeTrackColor: Colors.white,
                    onChanged: (value) => store.setRestaurantOpen(value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Order handling'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  SwitchListTile(
                    value: restaurant.autoAccept,
                    onChanged: (value) => store.setAutoAccept(value),
                    activeThumbColor: ProColors.emerald,
                    title: const Text(
                      'Auto-accept new orders',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Submitted orders move straight to Accepted.',
                      style: TextStyle(fontSize: 10, color: ProColors.muted),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Average prep time',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Shown to customers and couriers.',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: ProColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _Stepper(
                          value: restaurant.prepMinutes,
                          onMinus: restaurant.prepMinutes <= 5
                              ? null
                              : () => store.setPrepMinutes(
                                    restaurant.prepMinutes - 5,
                                  ),
                          onPlus: restaurant.prepMinutes >= 90
                              ? null
                              : () => store.setPrepMinutes(
                                    restaurant.prepMinutes + 5,
                                  ),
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
            child: ProSectionTitle('Opening hours'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _hoursRow(
                    context,
                    'Opens',
                    restaurant.opening,
                    () => _pickHours(context, store, true),
                  ),
                  const Divider(height: 1),
                  _hoursRow(
                    context,
                    'Closes',
                    restaurant.closing,
                    () => _pickHours(context, store, false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Commercial terms'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Column(
                children: [
                  _infoRow(
                    'ZemenGo commission',
                    '${restaurant.commissionPercent}% of food subtotal',
                  ),
                  const Divider(height: 18),
                  _infoRow('Delivery fee', 'Set by ZemenGo · paid to courier'),
                  const Divider(height: 18),
                  _infoRow('Payouts', 'Settled by the ZemenGo finance team'),
                  const Divider(height: 18),
                  _infoRow(
                    'Restaurant ID',
                    restaurant.id,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Store profile'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Column(
                children: [
                  _infoRow('Name', restaurant.name),
                  const Divider(height: 18),
                  _infoRow('Category', restaurant.category),
                  const Divider(height: 18),
                  _infoRow('Area', restaurant.area),
                  const Divider(height: 18),
                  _infoRow('Rating', '${restaurant.rating} ★'),
                  const Divider(height: 18),
                  _infoRow('Application', restaurant.status.label),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              color: ProColors.primarySoft,
              border: false,
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: ProColors.primary, size: 18),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'Menus, hours and availability are stored locally in this '
                      'demo. The AdminWebsite keeps its own sample dataset.',
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.45,
                        color: ProColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hoursRow(
    BuildContext context,
    String label,
    String value,
    VoidCallback onTap,
  ) =>
      ListTile(
        onTap: onTap,
        dense: true,
        title: Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ProColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.schedule_rounded,
              size: 16,
              color: ProColors.muted,
            ),
          ],
        ),
      );

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          _button(Icons.remove_rounded, onMinus),
          SizedBox(
            width: 50,
            child: Text(
              '$value min',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _button(Icons.add_rounded, onPlus),
        ],
      );

  Widget _button(IconData icon, VoidCallback? onTap) => Material(
        color: ProColors.canvas,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(
              icon,
              size: 16,
              color: onTap == null ? ProColors.line : ProColors.ink,
            ),
          ),
        ),
      );
}
