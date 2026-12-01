import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'restaurant_shell.dart';

class RestaurantEarningsScreen extends StatelessWidget {
  const RestaurantEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final restaurant = store.restaurant;
    final weekGross = store.restaurantWeekNet + store.restaurantCommissionWeek;
    final delivered = store.deliveredOrders;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const RestaurantHeader(),
          const ProPageHeader(
            title: 'Earnings',
            subtitle: 'Your statement, commission and settled orders.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              color: ProColors.emerald,
              border: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Net earnings this week',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: .82),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    birr(store.restaurantWeekNet),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1.1,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'After ${restaurant.commissionPercent}% ZemenGo commission · '
                    'delivery fees are not restaurant revenue.',
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.4,
                      color: Colors.white.withValues(alpha: .78),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _LightStat(
                        label: 'Today net',
                        value: birr(store.restaurantTodayNet),
                      ),
                      const SizedBox(width: 18),
                      _LightStat(
                        label: 'Commission',
                        value: birr(store.restaurantCommissionWeek),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Column(
                children: [
                  _statementRow('Gross food sales', birr(weekGross)),
                  _statementRow(
                    'ZemenGo commission',
                    '-${birr(store.restaurantCommissionWeek)}',
                    color: ProColors.danger,
                  ),
                  const Divider(height: 20),
                  _statementRow(
                    'Net earnings',
                    birr(store.restaurantWeekNet),
                    bold: true,
                    color: ProColors.emerald,
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 13, color: ProColors.muted),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'This week · Monday to today. Amounts in whole Birr.',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: ProColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Settled orders'),
          ),
          if (delivered.isEmpty)
            const ProEmpty(
              icon: Icons.receipt_long_outlined,
              title: 'No settled orders yet',
              body: 'Delivered orders appear here with their commission.',
            )
          else
            ...delivered.take(12).map(
                  (order) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _OrderEarning(order: order, percent: restaurant.commissionPercent),
                  ),
                ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Statement ledger'),
          ),
          if (store.restaurantLedger.isEmpty)
            const ProEmpty(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No ledger entries',
              body: 'Earnings appear after an order is delivered.',
            )
          else
            ...store.restaurantLedger.take(20).map(
                  (entry) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 7),
                    child: _LedgerTile(entry: entry),
                  ),
                ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              color: ProColors.canvas,
              border: false,
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.account_balance_outlined,
                      size: 17, color: ProColors.muted),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Payouts are handled by the ZemenGo finance team. '
                      'This demo shows the statement only; no money moves.',
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.5,
                        color: ProColors.muted,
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

  Widget _statementRow(
    String label,
    String value, {
    bool bold = false,
    Color color = ProColors.ink,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: bold ? 12.5 : 11.5,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                  color: bold ? ProColors.ink : ProColors.muted,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: bold ? 16 : 12,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      );
}

class _LightStat extends StatelessWidget {
  const _LightStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                color: Colors.white.withValues(alpha: .72),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
}

class _OrderEarning extends StatelessWidget {
  const _OrderEarning({required this.order, required this.percent});
  final RestaurantOrder order;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final commission = (order.subtotalBirr * percent / 100).round();
    final net = order.subtotalBirr - commission;
    return ProCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: ProColors.emeraldSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 17,
              color: ProColors.emerald,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.id,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${order.customerName} · ${order.payment.label}',
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                birr(net),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: ProColors.emerald,
                ),
              ),
              Text(
                'commission ${birr(commission)}',
                style: const TextStyle(
                  fontSize: 8.5,
                  color: ProColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final positive = entry.amountBirr >= 0;
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      child: Row(
        children: [
          Icon(
            positive
                ? Icons.add_circle_outline_rounded
                : Icons.remove_circle_outline_rounded,
            size: 18,
            color: positive ? ProColors.emerald : ProColors.danger,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  proDate(entry.date),
                  style: const TextStyle(
                    fontSize: 9,
                    color: ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${positive ? '+' : ''}${birr(entry.amountBirr)}',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: positive ? ProColors.emerald : ProColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
