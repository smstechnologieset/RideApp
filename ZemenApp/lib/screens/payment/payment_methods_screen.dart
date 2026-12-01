import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/polished_components.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Payment')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        const SectionLabel('Accepted methods'),
        const GroupedSection(
          children: [
            SettingRow(
              title: 'Cash',
              subtitle: 'Pay the driver or courier directly',
              icon: Icons.payments_outlined,
            ),
            SettingRow(
              title: 'Chapa',
              subtitle: 'Simulated digital payment · no money collected',
              icon: Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Choose Cash or Chapa when you book a ride, order food or preview a '
          'package. No money is collected or transferred in this demo, and no '
          'top-up or bank card is needed for the presentation.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        const Align(alignment: Alignment.centerLeft, child: DemoChip()),
      ],
    ),
  );
}
