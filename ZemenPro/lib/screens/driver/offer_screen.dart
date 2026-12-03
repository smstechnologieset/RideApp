import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/gebeta_map_widget.dart';
import '../../widgets/pro_ui.dart';
import 'job_flow_screen.dart';

class OfferScreen extends StatefulWidget {
  const OfferScreen({super.key, required this.jobId});
  final String jobId;

  @override
  State<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends State<OfferScreen> {
  static const _offerSeconds = 30;
  int _seconds = _offerSeconds;
  Timer? _timer;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    ProStore.instance.refreshJobRoute(widget.jobId);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds <= 0) {
        _timer?.cancel();
        _expire();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _expire() async {
    if (_handled) return;
    _handled = true;
    await ProStore.instance.declineJob(widget.jobId);
    if (!mounted) return;
    proSnack(context, 'Request expired — it was offered to another driver.');
    Navigator.of(context).pop();
  }

  Future<void> _accept() async {
    if (_handled) return;
    _handled = true;
    _timer?.cancel();
    await ProStore.instance.acceptJob(widget.jobId);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => JobFlowScreen(jobId: widget.jobId),
      ),
    );
  }

  Future<void> _decline() async {
    if (_handled) return;
    _handled = true;
    _timer?.cancel();
    await ProStore.instance.declineJob(widget.jobId);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final matches = store.jobs.where((j) => j.id == widget.jobId);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Request unavailable')));
    }
    final job = matches.first;
    final ratio = (_seconds / _offerSeconds).clamp(0.0, 1.0);
    final urgent = _seconds <= 8;
    return Scaffold(
      backgroundColor: ProColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _decline,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  const Spacer(),
                  ProPill(
                    'NEW REQUEST',
                    color: ProColors.emerald,
                    background: ProColors.emeraldSoft,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 18),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: CircularProgressIndicator(
                                value: ratio,
                                strokeWidth: 5,
                                backgroundColor: ProColors.canvas,
                                color: urgent
                                    ? ProColors.danger
                                    : ProColors.emerald,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Text(
                              '$_seconds',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: urgent
                                    ? ProColors.danger
                                    : ProColors.ink,
                                letterSpacing: -.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.kind.label,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.7,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${job.distanceKm.toStringAsFixed(1)} km · ${job.minutes} min · ${job.payment.label}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ProColors.muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Offer expires in $_seconds seconds',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: urgent
                                    ? ProColors.danger
                                    : ProColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: GebetaMapWidget(
                      height: 205,
                      showRoute: true,
                      showDriverPin: true,
                      pickupLabel: job.pickup.name,
                      destinationLabel: job.destination.name,
                      pickupLat: job.pickup.latitude,
                      pickupLon: job.pickup.longitude,
                      destLat: job.destination.latitude,
                      destLon: job.destination.longitude,
                      routeCoordinates: job.route,
                      driverProgress: 0,
                      bottomPadding: 0,
                      quietMap: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ProCard(
                    child: Column(
                      children: [
                        _addressRow(
                          ProColors.emerald,
                          'Pickup',
                          job.pickup.name,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 5, top: 2),
                          child: Row(
                            children: [
                              Container(
                                width: 1.5,
                                height: 18,
                                color: ProColors.line,
                              ),
                            ],
                          ),
                        ),
                        _addressRow(
                          ProColors.primary,
                          'Drop-off',
                          job.destination.name,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ProCard(
                    child: Column(
                      children: [
                        _moneyRow('Customer fare', birr(job.fareBirr)),
                        _moneyRow(
                          'ZemenGo commission (${store.driver.commissionPercent}%)',
                          '-${birr(job.commissionBirr)}',
                          color: ProColors.danger,
                        ),
                        const Divider(height: 20),
                        _moneyRow(
                          'You earn',
                          birr(job.netBirr),
                          bold: true,
                          color: ProColors.emerald,
                        ),
                        if (job.payment == PaymentMethod.cash) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: ProColors.amber.withValues(alpha: .10),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.payments_outlined,
                                  size: 15,
                                  color: ProColors.amber,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Collect cash from the customer. Commission is taken from your prepaid credit.',
                                    style: TextStyle(
                                      fontSize: 10,
                                      height: 1.4,
                                      color: ProColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (job.items.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ProCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (job.restaurantName.isNotEmpty) ...[
                            Text(
                              job.restaurantName,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          ...job.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 14,
                                    color: ProColors.muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ProAvatar(job.customerInitials, size: 34),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.customerName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Customer · ${job.customerPhone}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: ProColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: ProColors.line)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _decline,
                        child: const Text('Decline'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _accept,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ProColors.emerald,
                        ),
                        child: Text('Accept · ${birr(job.netBirr)}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addressRow(Color color, String label, String value) => Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: ProColors.muted,
                    letterSpacing: .3,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _moneyRow(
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
                fontSize: bold ? 17 : 12,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: color,
                letterSpacing: bold ? -.4 : 0,
              ),
            ),
          ],
        ),
      );
}
