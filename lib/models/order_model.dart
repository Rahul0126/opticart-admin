import 'package:cloud_firestore/cloud_firestore.dart';

class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.documentId,
    required this.customerId,
    required this.customer,
    required this.email,
    required this.date,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String documentId;
  final String customerId;
  final String customer;
  final String email;
  final String date;
  final int items;
  final double total;
  final String status;
  final DateTime? createdAt;

  factory StoreOrder.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final items = data['items'];
    return StoreOrder(
      id: (data['orderId'] ?? doc.id).toString(),
      documentId: doc.id,
      customerId: (data['buyerId'] ?? '').toString(),
      customer: (data['buyerName'] ?? 'Customer').toString(),
      email: (data['buyerEmail'] ?? '').toString(),
      date: createdAt == null ? 'Recently placed' : _formatDate(createdAt),
      items:
          (data['itemCount'] as num?)?.toInt() ??
          (items is List ? items.length : 1),
      total: (data['totalAmount'] as num? ?? 0).toDouble(),
      status: (data['status'] ?? 'Processing').toString(),
      createdAt: createdAt,
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
