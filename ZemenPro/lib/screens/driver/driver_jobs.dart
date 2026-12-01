import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'driver_shell.dart';
import 'job_flow_screen.dart';

class DriverJobsScreen extends StatefulWidget {
  const DriverJobsScreen({super.key});

  @override
  State<DriverJobsScreen> createState() => _DriverJobsScreenState();
}

class _DriverJobsScreenState extends State<DriverJobsScreen> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final all = [...store.jobs]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final jobs = switch (_filter) {
      1 => all.where((j) => j.active).toList(),
      2 => all.where((j) => j.status == JobStatus.completed).toList(),
      _ => all,
    };
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const DriverHeader(),
          const ProPageHeader(
            title: 'Jobs',
            subtitle: 'Every request, pickup and delivery in one place.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: _FilterChip(
                      label: const ['All', 'Active', 'Completed'][i],
                      selected: _filter == i,
                      onTap: () => setState(() => _filter = i),
                    ),
                  ),
                  if (i < 2) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: jobs.isEmpty
                ? ProEmpty(
                    icon: Icons.receipt_long_outlined,
                    title: switch (_filter) {
                      1 => 'No active jobs',
                      2 => 'No completed jobs',
                      _ => 'No jobs yet',
                    },
                    body: _filter == 2
                        ? 'Completed jobs and their receipts appear here.'
                        : 'Use “Simulate incoming request” on the home screen to create work.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: jobs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) => _JobTile(job: jobs[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? ProColors.ink : Colors.white,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: selected ? ProColors.ink : ProColors.line,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : ProColors.muted,
              ),
            ),
          ),
        ),
      );
}

class _JobTile extends StatelessWidget {
  const _JobTile({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    final icon = switch (job.kind) {
      JobKind.ride => Icons.local_taxi_rounded,
      JobKind.food => Icons.delivery_dining_rounded,
      JobKind.package => Icons.inventory_2_rounded,
    };
    return ProCard(
      onTap: () {
        if (job.active) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => JobFlowScreen(jobId: job.id),
            ),
          );
        } else if (job.status == JobStatus.completed) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ReceiptScreen(jobId: job.id),
            ),
          );
        }
      },
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ProColors.canvas,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: ProColors.muted),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      job.kind.label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ProPill(
                      job.status.label,
                      color: jobColor(job.status),
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${job.pickup.name} → ${job.destination.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: ProColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${job.id} · ${shortDate(job.createdAt)} · ${job.payment.label}',
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: ProColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                birr(job.netBirr),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: job.status == JobStatus.completed
                      ? ProColors.emerald
                      : ProColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Icon(
                job.active
                    ? Icons.arrow_forward_rounded
                    : Icons.chevron_right_rounded,
                size: 16,
                color: ProColors.muted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
