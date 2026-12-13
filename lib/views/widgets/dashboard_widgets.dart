import 'package:flutter/material.dart';

import '../../models/dashboard_model.dart';

const _green = Color(0xFF18866B);
const _muted = Color(0xFF75817B);

BoxDecoration _card() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0xFFEAEEEA)),
);

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({required this.compact, super.key});
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (compact) ...[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.remove_red_eye_outlined, color: Colors.white),
        ),
        const SizedBox(width: 9),
        const Text(
          'opticart',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ],
      const Spacer(),
      const Icon(Icons.lock_outline, size: 18, color: _muted),
      const SizedBox(width: 6),
      const Text(
        'Private seller workspace',
        style: TextStyle(fontSize: 12, color: _muted),
      ),
    ],
  );
}

class MetricGrid extends StatelessWidget {
  const MetricGrid({required this.metrics, required this.wide, super.key});
  final List<DashboardMetric> metrics;
  final bool wide;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: metrics.length,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: wide ? 4 : 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      mainAxisExtent: 120,
    ),
    itemBuilder: (_, index) {
      final metric = metrics[index];
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: _card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(metric.icon, color: metric.color),
                const Spacer(),
                Flexible(
                  child: Text(
                    metric.change,
                    textAlign: TextAlign.end,
                    style: const TextStyle(color: _green, fontSize: 10),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              metric.title,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            Text(
              metric.value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    },
  );
}

class RecentOrdersCard extends StatelessWidget {
  const RecentOrdersCard({
    required this.orders,
    required this.wide,
    required this.onViewAll,
    super.key,
  });
  final List<DashboardOrder> orders;
  final bool wide;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: _card(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent orders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(onPressed: onViewAll, child: const Text('View all')),
          ],
        ),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text('No orders yet.', style: TextStyle(color: _muted)),
          ),
        for (final order in orders)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFEAF1ED),
              child: Text(
                order.customer.isEmpty ? '?' : order.customer[0].toUpperCase(),
              ),
            ),
            title: Text(
              wide ? '${order.id} · ${order.customer}' : order.customer,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${order.date} · ${order.status}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: Text(
              order.amount,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    ),
  );
}
