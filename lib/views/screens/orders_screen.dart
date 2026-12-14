import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/store_data_repository.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final repository = StoreDataRepository();
  String filter = 'All orders';
  static const filters = [
    'All orders',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Orders',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: repository.watchOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return _OrdersMessage(
            'Could not load your orders. Check Firestore rules.',
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final allOrders = StoreOrder.newestFirst(
          snapshot.data!.docs.map(StoreOrder.fromDocument),
        );
        final orders = filter == 'All orders'
            ? allOrders
            : allOrders.where((order) => order.status == filter).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          children: [
            const Text(
              'Orders for products in your catalog',
              style: TextStyle(color: Color(0xFF75817B)),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final value in filters)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: Text(value),
                        selected: filter == value,
                        onSelected: (_) => setState(() => filter = value),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${orders.length} orders',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (orders.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: Text('No orders yet.')),
              ),
            for (final order in orders)
              _OrderCard(order: order, onAdvance: () => _advance(order)),
          ],
        );
      },
    ),
  );

  Future<void> _advance(StoreOrder order) async {
    final next = order.status == 'Processing' ? 'Shipped' : 'Delivered';
    try {
      await repository.updateOrderStatus(order.documentId, next);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update order: $error')),
        );
    }
  }
}

class _OrdersMessage extends StatelessWidget {
  const _OrdersMessage(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onAdvance});
  final StoreOrder order;
  final VoidCallback onAdvance;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 11),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: Color(0xFFEAEEEA)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.id,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              _StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(order.customer),
          if (order.email.isNotEmpty)
            Text(
              order.email,
              style: const TextStyle(fontSize: 11, color: Color(0xFF75817B)),
            ),
          Text(
            '${order.date} · ${order.items} ${order.items == 1 ? 'item' : 'items'}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF75817B)),
          ),
          const SizedBox(height: 5),
          Text(
            'Payment: ${order.paymentMethod} · ${order.paymentStatus}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF75817B)),
          ),
          Text(
            order.inventoryRestored
                ? 'Stock restored'
                : order.inventoryAdjusted
                ? 'Stock deducted'
                : order.status == 'Cancelled'
                ? 'No stock change (cancelled)'
                : 'Stock update pending',
            style: TextStyle(
              fontSize: 11,
              color: order.inventoryAdjusted || order.inventoryRestored
                  ? const Color(0xFF18866B)
                  : const Color(0xFF75817B),
            ),
          ),
          if (order.paymentReference.isNotEmpty)
            Text(
              'Reference: ${order.paymentReference}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF75817B)),
            ),
          const Divider(height: 22),
          Row(
            children: [
              Text(
                '₹${order.total.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (order.status == 'Processing' || order.status == 'Shipped')
                OutlinedButton(
                  onPressed: onAdvance,
                  child: Text(
                    order.status == 'Processing'
                        ? 'Mark shipped'
                        : 'Mark delivered',
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = status == 'Processing'
        ? const Color(0xFFB36A00)
        : status == 'Cancelled'
        ? const Color(0xFFB54747)
        : const Color(0xFF18765E);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
