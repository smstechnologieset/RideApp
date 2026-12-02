import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'driver_shell.dart';

Future<void> showDriverTopUpSheet(BuildContext context, ProStore store) async {
  final customController = TextEditingController();
  await showProSheet<void>(
    context,
    title: 'Top up prepaid credit',
    child: StatefulBuilder(
      builder: (context, setSheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProDemoNotice(
            text:
                'Commission (15%) is deducted from your prepaid credit on cash jobs. Demo Chapa top-ups are instant and do not charge money.',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in [100, 250, 500, 1000])
                SizedBox(
                  width: 150,
                  child: OutlinedButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await store.topUp(amount);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      proSnackWith(
                        messenger,
                        '${birr(amount)} added to prepaid credit',
                      );
                    },
                    child: Text('+ ${birr(amount)}'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: customController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Custom amount (ETB)',
              hintText: 'e.g. 350',
              prefixText: 'ETB  ',
            ),
            onChanged: (_) => setSheet(() {}),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final value = int.tryParse(customController.text.trim()) ?? 0;
              if (value <= 0) {
                proSnack(context, 'Enter a valid Birr amount.', error: true);
                return;
              }
              final messenger = ScaffoldMessenger.of(context);
              await store.topUp(value);
              if (!context.mounted) return;
              Navigator.pop(context);
              proSnackWith(
                messenger,
                '${birr(value)} added to prepaid credit',
              );
            },
            child: const Text('Add custom credit'),
          ),
        ],
      ),
    ),
  );
  customController.dispose();
}

class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  Future<void> _topUp(BuildContext context, ProStore store) =>
      showDriverTopUpSheet(context, store);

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
            title: 'Earnings',
            subtitle: 'Prepaid credit, commission and Chapa payable.',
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
                    'Available payable',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: .82),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    birr(store.payableBirr),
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
                    'Chapa fares collected by ZemenGo, paid out to you.',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: .78),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _LightStat(
                        label: 'Prepaid credit',
                        value: birr(driver.creditBirr),
                      ),
                      const SizedBox(width: 18),
                      _LightStat(
                        label: 'Commission this week',
                        value: birr(store.commissionThisWeek),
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
            child: Row(
              children: [
                Expanded(
                  child: ProCard(
                    padding: const EdgeInsets.all(14),
                    child: ProStat(
                      label: 'Today net',
                      value: birr(store.todayNetBirr),
                      icon: Icons.today_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: ProCard(
                    padding: const EdgeInsets.all(14),
                    child: ProStat(
                      label: 'This week net',
                      value: birr(store.weekNetBirr),
                      icon: Icons.date_range_rounded,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: ProColors.primarySoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: ProColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Keep your credit topped up',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          driver.creditBirr < 50
                              ? 'Below the ETB 50 minimum. Top up to go online.'
                              : 'Minimum balance to go online is ETB 50.',
                          style: const TextStyle(
                            fontSize: 10,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _topUp(context, store),
                    style: TextButton.styleFrom(
                      foregroundColor: ProColors.primary,
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Top up',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Ledger'),
          ),
          if (store.ledger.isEmpty)
            const ProEmpty(
              icon: Icons.receipt_long_outlined,
              title: 'No entries yet',
              body: 'Complete a job to start your ledger.',
            )
          else
            ...store.ledger.take(30).map(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16, color: ProColors.muted),
                      SizedBox(width: 6),
                      Text(
                        'How money works',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cash: you collect the fare and ZemenGo deducts '
                    '${driver.commissionPercent}% commission from prepaid credit.\n'
                    'Chapa: ZemenGo collects the fare and your net earning is '
                    'added to payable.\n'
                    'All amounts are whole Ethiopian Birr.',
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.55,
                      color: ProColors.muted,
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

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final positive = entry.amountBirr >= 0;
    final icon = switch (entry.account) {
      'collection' => Icons.payments_outlined,
      'payable' => Icons.account_balance_outlined,
      'commission' => Icons.percent_rounded,
      _ => Icons.bolt_rounded,
    };
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ProColors.canvas,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: ProColors.muted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  proDate(entry.date),
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${positive ? '+' : ''}${birr(entry.amountBirr)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: positive ? ProColors.emerald : ProColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
