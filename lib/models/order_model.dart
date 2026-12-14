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
    required this.paymentMethod,
    required this.paymentStatus,
    required this.paymentReference,
    required this.inventoryAdjusted,
    required this.inventoryRestored,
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
  final String paymentMethod;
  final String paymentStatus;
  final String paymentReference;
  final bool inventoryAdjusted;
  final bool inventoryRestored;

  factory StoreOrder.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final items = data['items'];
    return StoreOrder(
      id: (data['orderId'] ?? doc.id).toString(),
      documentId: doc.id,
      customerId: (data['buyerId'] ?? data['userId'] ?? '').toString(),
      customer: (data['buyerName'] ?? data['userName'] ?? 'Customer')
          .toString(),
      email: (data['buyerEmail'] ?? data['userEmail'] ?? '').toString(),
      date: createdAt == null ? 'Recently placed' : _formatDate(createdAt),
      items:
          (data['itemCount'] as num?)?.toInt() ??
          (items is List ? items.length : 1),
      total: (data['totalAmount'] as num? ?? 0).toDouble(),
      status: (data['status'] ?? 'Processing').toString(),
      createdAt: createdAt,
      paymentMethod: (data['paymentMethod'] ?? 'Not provided').toString(),
      paymentStatus: (data['paymentStatus'] ?? 'Not recorded').toString(),
      paymentReference:
          (data['paymentReference'] ?? data['transactionId'] ?? '').toString(),
      inventoryAdjusted: data['inventoryAdjusted'] == true,
      inventoryRestored: data['inventoryRestored'] == true,
    );
  }

  static List<StoreOrder> newestFirst(Iterable<StoreOrder> orders) {
    final sorted = orders.toList();
    sorted.sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate == null) return bDate == null ? 0 : 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return sorted;
  }

  static String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
