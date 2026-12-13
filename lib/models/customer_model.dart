import 'order_model.dart';

class StoreCustomer {
  const StoreCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.orders,
    required this.spent,
    required this.joined,
  });

  final String id;
  final String name;
  final String email;
  final int orders;
  final double spent;
  final String joined;

  static List<StoreCustomer> fromOrders(List<StoreOrder> orders) {
    final grouped = <String, List<StoreOrder>>{};
    for (final order in orders) {
      if (order.customerId.isEmpty) continue;
      grouped.putIfAbsent(order.customerId, () => []).add(order);
    }
    return grouped.entries.map((entry) {
        final customerOrders = entry.value;
        final latest = customerOrders
            .map((order) => order.createdAt)
            .whereType<DateTime>()
            .fold<DateTime?>(
              null,
              (current, next) =>
                  current == null || next.isBefore(current) ? next : current,
            );
        final firstOrder = customerOrders.first;
        return StoreCustomer(
          id: entry.key,
          name: firstOrder.customer,
          email: firstOrder.email,
        orders: customerOrders.map((order) => order.id).toSet().length,
        spent: customerOrders
            .where((order) => order.status != 'Cancelled')
            .fold(0, (total, order) => total + order.total),
          joined: latest == null
              ? '—'
              : '${latest.day}/${latest.month}/${latest.year}',
        );
      }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}
