import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../widgets/pro_ui.dart';
import 'pro_otp_screen.dart';

class ProPhoneLoginScreen extends StatefulWidget {
  const ProPhoneLoginScreen({
    super.key,
    required this.role,
    this.vehicle = VehicleKind.car,
  });

  final PartnerRole role;
  final VehicleKind vehicle;

  @override
  State<ProPhoneLoginScreen> createState() => _ProPhoneLoginScreenState();
}

class _ProPhoneLoginScreenState extends State<ProPhoneLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController(text: '911234567');

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProOtpScreen(
          role: widget.role,
          vehicle: widget.vehicle,
          phoneNumber: ProStore.normalizePhone(_phone.text)!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleContext = widget.role == PartnerRole.driver
        ? 'Driver partner · ${widget.vehicle.label} (${widget.vehicle.hint})'
        : 'Restaurant partner · Kategna Restaurant';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const ProBrandLogo(size: 80),
                    const SizedBox(width: 12),
                    ProPill(
                      'ZEMEN PRO',
                      color: ProColors.emerald,
                      background: ProColors.emeraldSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome to Zemen Pro',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$roleContext\nSign in with your Ethiopian mobile number.',
                  style: const TextStyle(
                    color: ProColors.muted,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                const ProDemoNotice(
                  text:
                      'Presentation demo · No SMS will be sent. Use code 8429 on the next screen.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  key: const Key('pro_phone_input'),
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Ethiopian mobile number',
                    prefixText: '+251  ',
                    hintText: '911234567',
                  ),
                  validator: (value) =>
                      ProStore.normalizePhone(value ?? '') == null
                          ? 'Enter a valid 9-digit mobile number starting with 7 or 9.'
                          : null,
                  onFieldSubmitted: (_) => _continue(),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _continue,
                  child: const Text('Continue'),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Demo sign-in is local to this device. It does not contact a live partner server.',
                  style: TextStyle(
                    fontSize: 12,
                    color: ProColors.outline,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
