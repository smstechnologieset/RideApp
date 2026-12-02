import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import '../driver/driver_shell.dart';
import '../restaurant/restaurant_shell.dart';

class ProProfileSetupScreen extends StatefulWidget {
  const ProProfileSetupScreen({
    super.key,
    required this.role,
    required this.vehicle,
    required this.phoneNumber,
  });

  final PartnerRole role;
  final VehicleKind vehicle;
  final String phoneNumber;

  @override
  State<ProProfileSetupScreen> createState() => _ProProfileSetupScreenState();
}

class _ProProfileSetupScreenState extends State<ProProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _detail = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fillDemo();
  }

  void _fillDemo() {
    final store = ProStore.instance;
    if (widget.role == PartnerRole.driver) {
      _name.text = store.driver.name;
      _detail.text = switch (widget.vehicle) {
        VehicleKind.car => 'Toyota Vitz 2018',
        VehicleKind.motorbike => 'TVS Apache 160',
        VehicleKind.bicycle => 'Trek FX Delivery',
      };
    } else {
      _name.text = store.restaurant.name;
      _detail.text = store.restaurant.owner;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _enterWorkspace() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final store = ProScope.of(context);
    if (widget.role == PartnerRole.driver) {
      await store.selectDriverVehicle(widget.vehicle);
    }
    await store.completeLogin(
      role: widget.role,
      phone: widget.phoneNumber,
      profileName: _name.text,
      detailLine: _detail.text,
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => widget.role == PartnerRole.driver
            ? const DriverShell()
            : const RestaurantShell(),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.role == PartnerRole.driver;
    final previewAsset = isDriver
        ? widget.vehicle.asset
        : 'assets/images/food/habesha.webp';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Partner profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const ProBrandLogo(size: 76),
                    const SizedBox(width: 12),
                    ProPill(
                      isDriver
                          ? '${widget.vehicle.label.toUpperCase()} PARTNER'
                          : 'RESTAURANT PARTNER',
                      color: ProColors.emerald,
                      background: ProColors.emeraldSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  isDriver
                      ? 'Confirm your driver profile'
                      : 'Confirm your restaurant profile',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your demo partner profile, services and earnings stay saved on this device.',
                  style: TextStyle(color: ProColors.muted, height: 1.5),
                ),
                const SizedBox(height: 18),
                ProCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ProPhoto(
                          previewAsset,
                          width: 76,
                          height: 58,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDriver
                                  ? '${widget.vehicle.label} · ${ProStore.instance.driver.id}'
                                  : '${ProStore.instance.restaurant.area} · ${ProStore.instance.restaurant.id}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isDriver
                                  ? '${widget.vehicle.hint} · ${birr(ProStore.instance.driver.creditBirr)} credit'
                                  : 'Orders, menu, store hours & weekly statement',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ProColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ProDemoNotice(
                  text: 'Prefilled with demo data for quick testing.',
                  trailing: TextButton(
                    onPressed: () => setState(_fillDemo),
                    style: TextButton.styleFrom(
                      foregroundColor: ProColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 34),
                    ),
                    child: const Text(
                      'Reset fields',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('pro_profile_name'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: isDriver ? 'Full name' : 'Restaurant name',
                  ),
                  validator: (value) => (value ?? '').trim().length < 2
                      ? 'Enter at least 2 characters.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('pro_profile_detail'),
                  controller: _detail,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: isDriver ? 'Vehicle model' : 'Owner / Manager',
                  ),
                  validator: (value) => (value ?? '').trim().length < 2
                      ? 'Required to continue.'
                      : null,
                ),
                const SizedBox(height: 26),
                ElevatedButton(
                  onPressed: _saving ? null : _enterWorkspace,
                  child: Text(
                    _saving
                        ? 'Opening workspace…'
                        : isDriver
                            ? 'Enter Driver workspace'
                            : 'Enter Restaurant workspace',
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
