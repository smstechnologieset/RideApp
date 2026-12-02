import 'package:flutter/material.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'restaurant_shell.dart';

class RestaurantOrdersScreen extends StatefulWidget {
  const RestaurantOrdersScreen({super.key});

  @override
  State<RestaurantOrdersScreen> createState() => _RestaurantOrdersScreenState();
}

class _RestaurantOrdersScreenState extends State<RestaurantOrdersScreen> {
  int _filter = 0;

  void _simulate(BuildContext context, ProStore store) {
    if (!store.restaurant.open) {
      proSnack(context, 'Open the restaurant to receive orders.', error: true);
      return;
    }
    if (store.restaurant.menu.where((m) => m.available).isEmpty) {
      proSnack(context, 'Unpause a menu item before receiving orders.',
          error: true);
      return;
    }
    final order = store.simulateOrder();
    proSnack(context, 'New order ${order.id} received');
    showOrderDetail(context, order.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final live = store.liveOrders;
    final ready = live
        .where((o) =>
            o.stage == OrderStage.ready || o.stage == OrderStage.collected)
        .toList();
    final completed = store.deliveredOrders;
    final shown = switch (_filter) {
      1 => ready,
      2 => completed,
      _ => live,
    };
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const RestaurantHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: const ProPhoto(
                    'assets/images/food/restaurant_front.jpg',
                    width: 62,
                    height: 62,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.restaurant.name.replaceAll(' Restaurant', ''),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                          color: ProColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${store.restaurant.area} · ${store.restaurant.rating} ★',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ProColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ProCard(
              child: Row(
                children: [
                  Expanded(
                    child: ProStat(
                      label: 'Live orders',
                      value: '${live.length}',
                      icon: Icons.receipt_long_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 38,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: ProColors.line,
                  ),
                  Expanded(
                    child: ProStat(
                      label: 'Today net',
                      value: birr(store.restaurantTodayNet),
                      icon: Icons.trending_up_rounded,
                      color: ProColors.emerald,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 38,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: ProColors.line,
                  ),
                  Expanded(
                    child: ProStat(
                      label: 'Prep time',
                      value: '${store.restaurant.prepMinutes} min',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _simulate(context, store),
                icon: const Icon(Icons.add_alert_outlined, size: 18),
                label: const Text('Simulate incoming order'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: _FilterChip(
                      label: const ['Live', 'Ready', 'Completed'][i],
                      count: switch (i) {
                        0 => live.length,
                        1 => ready.length,
                        _ => completed.length,
                      },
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
          if (shown.isEmpty)
            ProEmpty(
              icon: Icons.storefront_outlined,
              title: _filter == 0
                  ? 'No live orders'
                  : _filter == 1
                      ? 'Nothing waiting for pickup'
                      : 'No completed orders',
              body: _filter == 0
                  ? 'Use “Simulate incoming order” to see the order board in action.'
                  : 'Orders will appear here as they move through the board.',
            )
          else
            ...shown.map(
              (order) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: OrderCard(orderId: order.id),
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
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final int count;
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : ProColors.muted,
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: .18)
                        : ProColors.canvas,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : ProColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final matches = store.orders.where((o) => o.id == orderId);
    if (matches.isEmpty) return const SizedBox.shrink();
    final order = matches.first;
    final next = _nextAction(order);
    return ProCard(
      onTap: () => showOrderDetail(context, order.id),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProPill(order.stage.label, color: stageColor(order.stage)),
              const SizedBox(width: 7),
              Text(
                order.id,
                style: const TextStyle(
                  fontSize: 10,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                _ago(order.createdAt),
                style: const TextStyle(
                  fontSize: 10,
                  color: ProColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ProAvatar(order.customerInitials, size: 36),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      order.lines
                          .map((l) => '${l.quantity}× ${l.name}')
                          .join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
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
                    birr(order.totalBirr),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                  Text(
                    order.payment.label,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: ProColors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (order.stage != OrderStage.delivered &&
              order.stage != OrderStage.cancelled) ...[
            const SizedBox(height: 11),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: _stageProgress(order.stage),
                minHeight: 4,
                backgroundColor: ProColors.canvas,
                color: stageColor(order.stage),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _stageHint(order),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: ProColors.muted,
                    ),
                  ),
                ),
                if (next != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      await next.$2();
                      if (!context.mounted) return;
                      proSnack(context, next.$3);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: next.$1.withValues(alpha: .12),
                      foregroundColor: next.$1,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Text(
                      next.$4,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  (Color, Future<void> Function(), String, String)? _nextAction(
    RestaurantOrder order,
  ) {
    final store = ProStore.instance;
    return switch (order.stage) {
      OrderStage.submitted => (
          ProColors.emerald,
          () => store.acceptOrder(order.id),
          'Order accepted',
          'Accept order',
        ),
      OrderStage.accepted => (
          ProColors.primary,
          () => store.startPreparing(order.id),
          'Preparing started',
          'Start preparing',
        ),
      OrderStage.preparing => (
          ProColors.emerald,
          () => store.markReady(order.id),
          'Order marked ready',
          'Mark ready',
        ),
      OrderStage.ready => (
          ProColors.cyan,
          () => store.advanceCourier(order.id),
          'Demo: courier collected the order',
          'Demo: courier collected',
        ),
      OrderStage.collected => (
          ProColors.emerald,
          () => store.advanceCourier(order.id),
          'Demo: order delivered',
          'Demo: mark delivered',
        ),
      _ => null,
    };
  }

  String _stageHint(RestaurantOrder order) => switch (order.stage) {
        OrderStage.submitted => 'Waiting for your decision',
        OrderStage.accepted => 'Start cooking when ready',
        OrderStage.preparing => 'Target ${_prepTime(order)} min prep',
        OrderStage.ready => order.courierName.isEmpty
            ? 'Waiting for a courier'
            : '${order.courierName} is collecting',
        OrderStage.collected => 'Courier is on the way',
        _ => '',
      };

  int _prepTime(RestaurantOrder order) => ProStore.instance.restaurant.prepMinutes;

  double _stageProgress(OrderStage stage) => switch (stage) {
        OrderStage.submitted => .08,
        OrderStage.accepted => .25,
        OrderStage.preparing => .45,
        OrderStage.ready => .65,
        OrderStage.collected => .85,
        OrderStage.delivered => 1,
        OrderStage.cancelled => 0,
      };
}

void showOrderDetail(BuildContext context, String orderId) {
  showProSheet<void>(
    context,
    title: 'Order detail',
    child: _OrderDetail(orderId: orderId),
  );
}

class _OrderDetail extends StatelessWidget {
  const _OrderDetail({required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final matches = store.orders.where((o) => o.id == orderId);
    if (matches.isEmpty) return const Text('Order unavailable');
    final order = matches.first;
    final canAct =
        order.stage != OrderStage.delivered && order.stage != OrderStage.cancelled;
    final actionLabel = switch (order.stage) {
      OrderStage.accepted => 'Start preparing',
      OrderStage.preparing => 'Mark ready for pickup',
      OrderStage.ready => 'Demo: courier collected',
      OrderStage.collected => 'Demo: mark delivered',
      _ => 'Close',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProPill(order.stage.label, color: stageColor(order.stage)),
            const SizedBox(width: 8),
            Text(
              order.id,
              style: const TextStyle(
                fontSize: 10.5,
                color: ProColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              _ago(order.createdAt),
              style: const TextStyle(fontSize: 10, color: ProColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ProCard(
          child: Column(
            children: [
              for (final line in order.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: ProColors.canvas,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${line.quantity}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          line.name,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                      Text(
                        birr(line.totalBirr),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 20),
              _row('Subtotal', birr(order.subtotalBirr)),
              _row('Delivery fee', birr(order.deliveryFeeBirr),
                  muted: true),
              _row('Total', birr(order.totalBirr), bold: true),
              _row(
                'ZemenGo commission (${store.restaurant.commissionPercent}%)',
                '-${birr((order.subtotalBirr * store.restaurant.commissionPercent / 100).round())}',
                muted: true,
              ),
              _row(
                'Your earning',
                birr(order.subtotalBirr -
                    (order.subtotalBirr *
                            store.restaurant.commissionPercent /
                            100)
                        .round()),
                bold: true,
                color: ProColors.emerald,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ProCard(
          child: Column(
            children: [
              _detailRow(Icons.person_outline_rounded, order.customerName,
                  order.customerPhone),
              const SizedBox(height: 8),
              _detailRow(Icons.place_outlined, 'Deliver to', order.address),
              const SizedBox(height: 8),
              _detailRow(Icons.payments_outlined, 'Payment',
                  '${order.payment.label} · ${birr(order.totalBirr)}'),
              if (order.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                _detailRow(Icons.sticky_note_2_outlined, 'Note', order.note),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ProCard(
          color: ProColors.canvas,
          border: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order journey',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final stage in [
                    OrderStage.submitted,
                    OrderStage.accepted,
                    OrderStage.preparing,
                    OrderStage.ready,
                    OrderStage.collected,
                    OrderStage.delivered,
                  ])
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: order.stage.index >= stage.index
                                  ? stageColor(stage)
                                  : ProColors.line,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stage.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w600,
                              color: order.stage.index >= stage.index
                                  ? ProColors.ink
                                  : ProColors.muted,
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
        const SizedBox(height: 14),
        if (order.stage == OrderStage.submitted)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await store.rejectOrder(order.id);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    proSnackWith(messenger, 'Order declined');
                  },
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await store.acceptOrder(order.id);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    proSnackWith(messenger, 'Order accepted');
                  },
                  child: const Text('Accept order'),
                ),
              ),
            ],
          )
        else if (canAct)
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              switch (order.stage) {
                case OrderStage.accepted:
                  await store.startPreparing(order.id);
                case OrderStage.preparing:
                  await store.markReady(order.id);
                case OrderStage.ready:
                case OrderStage.collected:
                  await store.advanceCourier(order.id);
                default:
                  break;
              }
              if (!context.mounted) return;
              Navigator.pop(context);
              proSnackWith(messenger, 'Order updated');
            },
            child: Text(actionLabel),
          )
        else
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
      ],
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    bool muted = false,
    Color color = ProColors.ink,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: bold ? 12 : 11,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                  color: muted ? ProColors.muted : ProColors.ink,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: bold ? 14 : 11,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      );

  Widget _detailRow(IconData icon, String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: ProColors.muted),
          const SizedBox(width: 8),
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
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

String _ago(DateTime value) {
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  return shortDate(value);
}
