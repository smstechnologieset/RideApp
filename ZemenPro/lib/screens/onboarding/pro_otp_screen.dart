import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../widgets/pro_ui.dart';
import 'pro_profile_setup_screen.dart';

class ProOtpScreen extends StatefulWidget {
  const ProOtpScreen({
    super.key,
    required this.role,
    required this.vehicle,
    required this.phoneNumber,
  });

  final PartnerRole role;
  final VehicleKind vehicle;
  final String phoneNumber;

  @override
  State<ProOtpScreen> createState() => _ProOtpScreenState();
}

class _ProOtpScreenState extends State<ProOtpScreen> {
  final _code = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _fillDemoOtp() {
    _code.text = ProStore.demoOtp;
    setState(() {});
  }

  void _verify() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ProProfileSetupScreen(
          role: widget.role,
          vehicle: widget.vehicle,
          phoneNumber: widget.phoneNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Verify your number')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.sms_outlined,
                    size: 52,
                    color: ProColors.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'One step closer',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Continue as ${widget.phoneNumber}',
                    style: const TextStyle(color: ProColors.muted),
                  ),
                  const SizedBox(height: 24),
                  ProDemoNotice(
                    text:
                        'Demo verification code: 8429\nNo SMS or live authentication is used.',
                    trailing: TextButton(
                      onPressed: _fillDemoOtp,
                      style: TextButton.styleFrom(
                        foregroundColor: ProColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 34),
                      ),
                      child: const Text(
                        'Fill 8429',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    key: const Key('pro_demo_otp'),
                    controller: _code,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 28, letterSpacing: 12),
                    decoration: const InputDecoration(
                      labelText: 'Four-digit demo code',
                      counterText: '',
                    ),
                    validator: (value) => value == ProStore.demoOtp
                        ? null
                        : 'Use the demo code 8429 to continue.',
                    onFieldSubmitted: (_) => _verify(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _verify,
                    child: const Text('Verify & Continue'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Change phone number'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
