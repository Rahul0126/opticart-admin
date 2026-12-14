import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/dashboard_model.dart';
import '../../models/order_model.dart';
import '../../services/store_data_repository.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.onViewOrders, super.key});
  final VoidCallback onViewOrders;

  @override
  Widget build(BuildContext context) {
    final repository = StoreDataRepository();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: repository.watchProducts(),
      builder: (context, productSnapshot) =>
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: repository.watchOrders(),
            builder: (context, orderSnapshot) {
              if (productSnapshot.hasError || orderSnapshot.hasError) {
                return const Scaffold(
                  body: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Could not load your store summary. Check Firestore rules.',
                      ),
                    ),
                  ),
                );
              }
              if (!productSnapshot.hasData || !orderSnapshot.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final orders = StoreOrder.newestFirst(
                orderSnapshot.data!.docs.map(StoreOrder.fromDocument),
              );
              final products = productSnapshot.data!.docs;
              final customers = orders
                  .map((order) => order.customerId)
                  .where((id) => id.isNotEmpty)
                  .toSet();
              final sales = orders
                  .where((order) => order.status != 'Cancelled')
                  .fold<double>(0, (sum, order) => sum + order.total);
              final metrics = [
                DashboardMetric(
                  'Sales',
                  '₹${sales.toStringAsFixed(0)}',
                  'All time',
                  Icons.currency_rupee,
                  const Color(0xFF18866B),
                ),
                DashboardMetric(
                  'Orders',
                  '${orders.map((order) => order.id).toSet().length}',
                  'All time',
                  Icons.shopping_bag_outlined,
                  const Color(0xFF617EC1),
                ),
                DashboardMetric(
                  'Products',
                  '${products.length}',
                  'Your catalog',
                  Icons.inventory_2_outlined,
                  const Color(0xFFCE8A34),
                ),
                DashboardMetric(
                  'Customers',
                  '${customers.length}',
                  'Ordered from you',
                  Icons.people_alt_outlined,
                  const Color(0xFF9973BB),
                ),
              ];
              final recentOrders = orders
                  .take(5)
                  .map(
                    (order) => DashboardOrder(
                      order.id,
                      order.customer,
                      order.date,
                      '₹${order.total.toStringAsFixed(0)}',
                      order.status,
                    ),
                  )
                  .toList();
              final userName = FirebaseAuth.instance.currentUser?.displayName
                  ?.trim();
              final greeting = (userName == null || userName.isEmpty)
                  ? (FirebaseAuth.instance.currentUser?.email ?? 'seller')
                  : userName;
              final wide = MediaQuery.sizeOf(context).width >= 900;

              return Scaffold(
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(wide ? 30 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DashboardHeader(compact: !wide),
                        const SizedBox(height: 28),
                        Text('Welcome, $greeting'),
                        const SizedBox(height: 5),
                        const Text(
                          'Here’s your store overview',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 15),
                        MetricGrid(metrics: metrics, wide: wide),
                        const SizedBox(height: 18),
                        RecentOrdersCard(
                          orders: recentOrders,
                          wide: wide,
                          onViewAll: onViewOrders,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }
}
