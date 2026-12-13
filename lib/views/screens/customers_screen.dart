import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../models/order_model.dart';
import '../../services/store_data_repository.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final repository = StoreDataRepository();
  final search = TextEditingController();
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Customers',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: repository.watchOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Could not load customers. Check Firestore rules.'),
            ),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final customers =
            StoreCustomer.fromOrders(
                  snapshot.data!.docs.map(StoreOrder.fromDocument).toList(),
                )
                .where(
                  (customer) =>
                      customer.name.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ||
                      customer.email.toLowerCase().contains(
                        query.toLowerCase(),
                      ),
                )
                .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          children: [
            const Text(
              'Customers who ordered your products',
              style: TextStyle(color: Color(0xFF75817B)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: search,
              onChanged: (value) => setState(() => query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search name or email',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Customer list',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '${customers.length} customers',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF75817B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (customers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: Text('No customers yet.')),
              ),
            for (final customer in customers) _CustomerCard(customer: customer),
          ],
        );
      },
    ),
  );
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer});
  final StoreCustomer customer;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: Color(0xFFEAEEEA)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFEAF3EF),
                child: Text(
                  customer.name.isEmpty ? '?' : customer.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF18866B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      customer.email,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF75817B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              _Stat(label: 'Orders', value: customer.orders.toString()),
              _Stat(
                label: 'Total spent',
                value: '₹${customer.spent.toStringAsFixed(0)}',
              ),
              _Stat(label: 'Customer since', value: customer.joined),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Color(0xFF75817B)),
        ),
      ],
    ),
  );
}
