import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/gebeta_map_widget.dart';
import '../../widgets/pro_ui.dart';
import 'driver_earnings.dart';
import 'driver_shell.dart';
import 'job_flow_screen.dart';
import 'offer_screen.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  void _simulate(BuildContext context, ProStore store, JobKind kind) {
    final blocked = store.driver.onlineBlockReason;
    if (blocked != null) {
      proSnack(context, blocked, error: true);
      return;
    }
    if (!store.driver.online) {
      proSnack(context, 'Go online before receiving requests.', error: true);
      return;
    }
    if (store.activeJob != null) {
      proSnack(context, 'Finish your active job first.', error: true);
      return;
    }
    final job = store.simulateIncoming(kind: kind);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => OfferScreen(jobId: job.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final driver = store.driver;
    final active = store.activeJob;
    final recent = store.completedJobs.take(3).toList();
    final services = driver.services.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const DriverHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: const ProPhoto(
                    'assets/images/people/driver.webp',
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: ProColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        driver.name.split(' ').first,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.8,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${driver.vehicle.label} · ${driver.plate} · ${driver.rating} ★',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: ProColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ProPhoto(
                    driver.vehicle.asset,
                    width: 62,
                    height: 46,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _OnlineCard(driver: driver, store: store),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ProStat(
                          label: 'Prepaid credit',
                          value: birr(driver.creditBirr),
                          icon: Icons.bolt_rounded,
                          color: driver.creditBirr < 50
                              ? ProColors.danger
                              : ProColors.ink,
                          hint: '${driver.commissionPercent}% fee per job',
                        ),
                      ),
                      const _Divider(),
                      Expanded(
                        child: ProStat(
                          label: 'Payable',
                          value: birr(store.payableBirr),
                          icon: Icons.account_balance_outlined,
                          color: ProColors.emerald,
                          hint: 'Chapa earnings',
                        ),
                      ),
                      const _Divider(),
                      Expanded(
                        child: ProStat(
                          label: 'Today net',
                          value: birr(store.todayNetBirr),
                          icon: Icons.trending_up_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          driver.creditBirr < 50
                              ? 'Credit below ETB 50 — top up to go online.'
                              : 'Working credit covers 15% cash job fees.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: driver.creditBirr < 50
                                ? ProColors.danger
                                : ProColors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => showDriverTopUpSheet(context, store),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded,
                            size: 16),
                        label: const Text('Add credit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (active != null) ...[
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ProSectionTitle('Active job'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ActiveJobCard(job: active),
            ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle(
              active != null ? 'Active route map' : 'Live Addis Ababa map',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: GebetaMapWidget(
                height: 220,
                showRoute: active != null,
                showDriverPin: true,
                pickupLabel: active?.pickup.name ?? 'Your area',
                destinationLabel: active?.destination.name ?? 'Addis Ababa',
                pickupLat: active?.pickup.latitude ?? 9.0108,
                pickupLon: active?.pickup.longitude ?? 38.7613,
                destLat: active?.destination.latitude ?? 9.0210,
                destLon: active?.destination.longitude ?? 38.8620,
                routeCoordinates: active?.route ?? const [],
                driverProgress: active?.progress ?? 0,
                bottomPadding: 0,
                quietMap: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Simulate incoming request'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              color: driver.online ? ProColors.emeraldSoft : ProColors.canvas,
              border: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sensors_rounded,
                        size: 18,
                        color: driver.online
                            ? ProColors.emerald
                            : ProColors.muted,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          driver.online
                              ? 'You are visible to customers nearby'
                              : 'Go online to receive work',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: driver.online
                                ? ProColors.emerald
                                : ProColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: services
                        .map(
                          (kind) => _SimulateButton(
                            kind: kind,
                            enabled: driver.online,
                            onTap: () => _simulate(context, store, kind),
                          ),
                        )
                        .toList(),
                  ),
                  if (!driver.online) ...[
                    const SizedBox(height: 10),
                    Text(
                      driver.onlineBlockReason ??
                          'Turn on the switch above to start.',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: ProColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ProSectionTitle('Your services'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                children: [
                  for (final kind in JobKind.values)
                    _ServiceRow(
                      kind: kind,
                      enabled: driver.services.contains(kind),
                      locked:
                          kind == JobKind.ride && driver.vehicle != VehicleKind.car,
                      onChanged: () => store.toggleService(kind),
                    ),
                ],
              ),
            ),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ProSectionTitle('Recent jobs'),
            ),
            ...recent.map(
              (job) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: _RecentJob(job: job),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.driver, required this.store});
  final DriverProfile driver;
  final ProStore store;

  @override
  Widget build(BuildContext context) {
    final blocked = driver.onlineBlockReason;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: driver.online
            ? const LinearGradient(
                colors: [ProColors.emerald, Color(0xFF005539)],
              )
            : null,
        color: driver.online ? null : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: driver.online ? ProColors.emerald : ProColors.line,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: driver.online
                  ? Colors.white.withValues(alpha: .16)
                  : ProColors.canvas,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              driver.online ? Icons.electric_bolt_rounded : Icons.power_settings_new_rounded,
              color: driver.online ? Colors.white : ProColors.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.online ? "You're online" : "You're offline",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: driver.online ? Colors.white : ProColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  driver.online
                      ? 'Requests are matched to your services.'
                      : blocked ?? 'Turn on to start accepting work.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: driver.online
                        ? Colors.white.withValues(alpha: .82)
                        : ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: driver.online,
            activeThumbColor: ProColors.emerald,
            activeTrackColor: Colors.white,
            onChanged: (value) async {
              await store.setOnline(value);
              if (value && driver.onlineBlockReason != null && context.mounted) {
                proSnack(context, driver.onlineBlockReason!, error: true);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: ProColors.line,
      );
}

class _SimulateButton extends StatelessWidget {
  const _SimulateButton({
    required this.kind,
    required this.enabled,
    required this.onTap,
  });
  final JobKind kind;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      JobKind.ride => Icons.local_taxi_rounded,
      JobKind.food => Icons.delivery_dining_rounded,
      JobKind.package => Icons.inventory_2_rounded,
    };
    return Material(
      color: enabled ? Colors.white : Colors.white.withValues(alpha: .5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: enabled ? ProColors.emerald : ProColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: enabled ? ProColors.emerald : ProColors.muted,
              ),
              const SizedBox(width: 5),
              Text(
                kind.label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: enabled ? ProColors.emerald : ProColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.kind,
    required this.enabled,
    required this.locked,
    required this.onChanged,
  });
  final JobKind kind;
  final bool enabled;
  final bool locked;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      JobKind.ride => Icons.local_taxi_rounded,
      JobKind.food => Icons.delivery_dining_rounded,
      JobKind.package => Icons.inventory_2_rounded,
    };
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? ProColors.primarySoft : ProColors.canvas,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? ProColors.primary : ProColors.muted,
        ),
      ),
      title: Text(
        kind.label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        locked
            ? 'Car owners only'
            : enabled
                ? 'Receiving requests'
                : 'Paused',
        style: const TextStyle(fontSize: 10, color: ProColors.muted),
      ),
      trailing: locked
          ? const Icon(Icons.lock_outline_rounded,
              size: 17, color: ProColors.muted)
          : Switch(
              value: enabled,
              onChanged: (_) => onChanged(),
              activeThumbColor: ProColors.emerald,
            ),
    );
  }
}

class _ActiveJobCard extends StatelessWidget {
  const _ActiveJobCard({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => JobFlowScreen(jobId: job.id)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ProPill(
                job.kind.short,
                color: ProColors.primary,
                dense: true,
              ),
              const SizedBox(width: 8),
              ProPill(
                job.status.label,
                color: jobColor(job.status),
                dense: true,
              ),
              const Spacer(),
              Text(
                birr(job.netBirr),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _RouteLine(job: job),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${job.customerName} · ${job.payment.label}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: ProColors.muted,
                  ),
                ),
              ),
              const Text(
                'Resume',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ProColors.primary,
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: ProColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 3),
                decoration: const BoxDecoration(
                  color: ProColors.emerald,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 1.5,
                height: 24,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: ProColors.line,
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: ProColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.pickup.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  job.destination.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _RecentJob extends StatelessWidget {
  const _RecentJob({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: ProColors.canvas,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              job.kind == JobKind.ride
                  ? Icons.local_taxi_rounded
                  : job.kind == JobKind.food
                      ? Icons.delivery_dining_rounded
                      : Icons.inventory_2_rounded,
              size: 18,
              color: ProColors.muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.kind.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${job.id} · ${shortDate(job.completedAt ?? job.createdAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            birr(job.netBirr),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: ProColors.emerald,
            ),
          ),
        ],
      ),
    );
  }
}
