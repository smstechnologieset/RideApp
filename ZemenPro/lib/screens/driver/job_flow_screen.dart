import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/gebeta_map_widget.dart';
import '../../widgets/pro_ui.dart';

class JobFlowScreen extends StatefulWidget {
  const JobFlowScreen({super.key, required this.jobId});
  final String jobId;

  @override
  State<JobFlowScreen> createState() => _JobFlowScreenState();
}

class _JobFlowScreenState extends State<JobFlowScreen> {
  Timer? _movement;
  bool _busy = false;
  int _recenter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncMovement();
      ProStore.instance.refreshJobRoute(widget.jobId);
    });
  }

  @override
  void dispose() {
    _movement?.cancel();
    super.dispose();
  }

  Job? get _job {
    final matches = ProStore.instance.jobs.where((j) => j.id == widget.jobId);
    return matches.isEmpty ? null : matches.first;
  }

  void _syncMovement() {
    final job = _job;
    _movement?.cancel();
    if (job == null || job.status != JobStatus.inProgress) return;
    _movement = Timer.periodic(const Duration(milliseconds: 700), (_) {
      final current = _job;
      if (current == null || current.status != JobStatus.inProgress) {
        _movement?.cancel();
        return;
      }
      if (current.progress >= 1) {
        _movement?.cancel();
        return;
      }
      ProStore.instance.setProgress(
        current.id,
        (current.progress + .012).clamp(0, 1),
      );
    });
  }

  Future<void> _advance() async {
    final job = _job;
    if (job == null || _busy) return;
    setState(() => _busy = true);
    if (job.status == JobStatus.offered) {
      await ProStore.instance.acceptJob(job.id);
    } else {
      await ProStore.instance.advanceJob(job.id);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _syncMovement();
  }

  Future<void> _complete() async {
    final job = _job;
    if (job == null || _busy) return;
    if (job.payment == PaymentMethod.cash) {
      final confirmed = await _askCash(job);
      if (confirmed != true) return;
    }
    if (job.needsOtp) {
      final ok = await _askOtp(job);
      if (ok != true) return;
    }
    setState(() => _busy = true);
    final creditBefore = ProStore.instance.driver.creditBirr;
    final done = await ProStore.instance.completeJob(
      job.id,
      otp: job.otp,
      cashCollected: job.payment == PaymentMethod.cash,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) {
      proSnack(context, 'The job could not be completed.', error: true);
      return;
    }
    _movement?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptScreen(
          jobId: job.id,
          creditBefore: creditBefore,
        ),
      ),
    );
  }

  Future<bool?> _askCash(Job job) async {
    var collected = true;
    return showProSheet<bool>(
      context,
      title: 'Cash payment',
      child: StatefulBuilder(
        builder: (context, setSheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Collect ${birr(job.fareBirr)} from ${job.customerName}. '
              'ZemenGo commission of ${birr(job.commissionBirr)} is taken from '
              'your prepaid credit.',
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: ProColors.muted,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ProColors.canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.payments_outlined, color: ProColors.emerald),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cash collected',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Switch(
                    value: collected,
                    activeThumbColor: ProColors.emerald,
                    onChanged: (v) => setSheet(() => collected = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: collected ? () => Navigator.pop(context, true) : null,
              child: Text('Complete · ${birr(job.netBirr)} net'),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _askOtp(Job job) async {
    final controller = TextEditingController();
    String? error;
    final result = await showProSheet<bool>(
      context,
      title: job.kind == JobKind.food ? 'Delivery code' : 'Recipient code',
      child: StatefulBuilder(
        builder: (context, setSheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ask ${job.customerName} for the 4-digit code to confirm this '
              '${job.kind == JobKind.food ? 'delivery' : 'package'}.',
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: ProColors.muted,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 10,
              ),
              decoration: InputDecoration(
                hintText: '0000',
                counterText: '',
                errorText: error,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Demo code: ${job.otp}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: ProColors.muted),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim() == job.otp) {
                  Navigator.pop(context, true);
                } else {
                  setSheet(() => error = 'Incorrect code. Try again.');
                }
              },
              child: const Text('Confirm delivery'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.dispose();
    return result;
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this job?'),
        content: const Text(
          'The job stays active. You can resume it from your home screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final job = _job;
    if (job == null) {
      return const Scaffold(body: Center(child: Text('Job unavailable')));
    }
    final height = MediaQuery.sizeOf(context).height;
    final actionLabel = switch (job.status) {
      JobStatus.offered => 'Accept request',
      JobStatus.accepted => "I've arrived at pickup",
      JobStatus.arrived => job.kind == JobKind.ride
          ? 'Start the ride'
          : 'Confirm pickup',
      JobStatus.inProgress => job.kind == JobKind.ride
          ? 'Complete ride'
          : 'Complete delivery',
      _ => 'Job complete',
    };
    final stageIndex = switch (job.status) {
      JobStatus.accepted => 0,
      JobStatus.arrived => 1,
      JobStatus.inProgress => 2,
      JobStatus.completed => 3,
      _ => 0,
    };
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GebetaMapWidget(
              height: height,
              showRoute: true,
              showDriverPin: true,
              pickupLabel: job.pickup.name,
              destinationLabel: job.destination.name,
              pickupLat: job.pickup.latitude,
              pickupLon: job.pickup.longitude,
              destLat: job.destination.latitude,
              destLon: job.destination.longitude,
              routeCoordinates: job.route,
              driverProgress: job.progress,
              bottomPadding: job.status == JobStatus.inProgress ? 295 : 260,
              recenterToken: _recenter,
              quietMap: true,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(
                children: [
                  _CircleButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: _confirmLeave,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ProPill(job.kind.short, dense: true),
                        const SizedBox(width: 6),
                        Text(
                          job.id,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: job.status == JobStatus.inProgress ? 330 : 290,
            child: Column(
              children: [
                _CircleButton(
                  icon: Icons.my_location_rounded,
                  onTap: () => setState(() => _recenter++),
                ),
                if (job.status == JobStatus.inProgress) ...[
                  const SizedBox(height: 10),
                  _CircleButton(
                    icon: Icons.fast_forward_rounded,
                    onTap: () => store.setProgress(
                      job.id,
                      (job.progress + .2).clamp(0, 1),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Advance',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: ProColors.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: ProColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 24,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ProPill(
                            job.status.label,
                            color: jobColor(job.status),
                          ),
                          const Spacer(),
                          Text(
                            birr(job.netBirr),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (var i = 0; i < 4; i++) ...[
                            Expanded(
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: i <= stageIndex
                                      ? ProColors.emerald
                                      : ProColors.line,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                            if (i < 3) const SizedBox(width: 4),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ProAvatar(job.customerInitials, size: 40),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.customerName,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${job.payment.label} · ${job.customerPhone}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: ProColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => proSnack(
                              context,
                              'Calling is simulated in this demo.',
                            ),
                            icon: const Icon(Icons.call_outlined),
                            style: IconButton.styleFrom(
                              backgroundColor: ProColors.emeraldSoft,
                              foregroundColor: ProColors.emerald,
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () => proSnack(
                              context,
                              'Chat is simulated in this demo.',
                            ),
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: ProColors.primarySoft,
                              foregroundColor: ProColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _addressRow(
                        ProColors.emerald,
                        job.status == JobStatus.inProgress ? 'From' : 'Pickup',
                        job.pickup.name,
                      ),
                      const SizedBox(height: 7),
                      _addressRow(
                        ProColors.primary,
                        job.status == JobStatus.inProgress ? 'To' : 'Drop-off',
                        job.destination.name,
                      ),
                      if (job.status == JobStatus.inProgress) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: job.progress,
                            minHeight: 6,
                            backgroundColor: ProColors.canvas,
                            color: ProColors.emerald,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(job.progress * 100).round()}% of the route · simulated movement',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: ProColors.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _busy
                              ? null
                              : job.status == JobStatus.inProgress
                                  ? _complete
                                  : _advance,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: job.status == JobStatus.inProgress
                                ? ProColors.emerald
                                : ProColors.primary,
                          ),
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(actionLabel),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressRow(Color color, String label, String value) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 52,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: ProColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: const Color(0x33000000),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: ProColors.ink),
          ),
        ),
      );
}

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.jobId, this.creditBefore});
  final String jobId;
  final int? creditBefore;

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final matches = store.jobs.where((j) => j.id == jobId);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Receipt unavailable')));
    }
    final job = matches.first;
    final currentCredit = store.driver.creditBirr;
    final previousCredit = creditBefore ??
        (job.payment == PaymentMethod.cash
            ? currentCredit + job.commissionBirr
            : currentCredit);
    final deducted = previousCredit - currentCredit;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: ProColors.emeraldSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 44,
                  color: ProColors.emerald,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Job complete',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${job.kind.label} · ${job.id}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: ProColors.muted),
            ),
            const SizedBox(height: 24),
            ProCard(
              color: ProColors.emerald,
              border: false,
              child: Column(
                children: [
                  Text(
                    'You earned',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    birr(job.netBirr),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    job.payment == PaymentMethod.cash
                        ? 'Cash collected · commission from credit'
                        : 'Chapa earning · added to payable',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProCard(
              child: Column(
                children: [
                  _row('Customer fare', birr(job.fareBirr)),
                  _row(
                    'Commission',
                    '-${birr(job.commissionBirr)}',
                    color: ProColors.danger,
                  ),
                  const Divider(height: 20),
                  _row(
                    'Net earning',
                    birr(job.netBirr),
                    bold: true,
                    color: ProColors.emerald,
                  ),
                  _row('Payment', job.payment.label),
                  _row('Distance', '${job.distanceKm.toStringAsFixed(1)} km'),
                  _row(
                    'Completed',
                    job.completedAt == null
                        ? '—'
                        : proDate(job.completedAt!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProCard(
              padding: const EdgeInsets.all(14),
              color: job.payment == PaymentMethod.cash
                  ? ProColors.primarySoft
                  : Colors.white,
              border: job.payment != PaymentMethod.cash,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: ProColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'Working prepaid credit',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (deducted > 0)
                        ProPill(
                          '-${birr(deducted)} fee',
                          color: ProColors.danger,
                          dense: true,
                        )
                      else
                        ProPill(
                          'Unchanged',
                          color: ProColors.emerald,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        birr(previousCredit),
                        style: const TextStyle(
                          fontSize: 13,
                          color: ProColors.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: ProColors.primary,
                        ),
                      ),
                      Text(
                        birr(currentCredit),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: currentCredit < 50
                              ? ProColors.danger
                              : ProColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    job.payment == PaymentMethod.cash
                        ? currentCredit < 50
                            ? 'Credit is now below ETB 50. Top up before going online again.'
                            : 'Cash fare collected directly; ${birr(job.commissionBirr)} platform fee was deducted from your credit.'
                        : 'Chapa trip: ${birr(job.commissionBirr)} fee was withheld from payout (${birr(job.netBirr)} added to payable).',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: ProColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    Color color = ProColors.ink,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: bold ? ProColors.ink : ProColors.muted,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: bold ? 15 : 12,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      );
}
