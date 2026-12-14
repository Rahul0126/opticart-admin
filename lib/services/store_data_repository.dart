import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StoreDataRepository {
  StoreDataRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get sellerId =>
      _auth.currentUser?.uid ??
      (throw StateError('Sign in to access store data.'));

  Stream<QuerySnapshot<Map<String, dynamic>>> watchProducts() => _firestore
      .collection('products')
      .where('sellerId', isEqualTo: sellerId)
      .snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchOrders() => _firestore
      .collection('seller_orders')
      .where('sellerId', isEqualTo: sellerId)
      .snapshots();

  Future<void> updateOrderStatus(String orderId, String status) => _firestore
      .collection('seller_orders')
      .doc(orderId)
      .update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> reconcileOrderInventory(String orderDocumentId) async {
    final seller = sellerId;
    final orderRef = _firestore
        .collection('seller_orders')
        .doc(orderDocumentId);

    await _firestore.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      final order = orderSnapshot.data();
      if (order == null) return;

      final status = (order['status'] ?? 'Processing').toString();
      final wasAdjusted = order['inventoryAdjusted'] == true;
      final wasRestored = order['inventoryRestored'] == true;
      final orderSellerId = (order['sellerId'] ?? '').toString();
      if (orderSellerId != seller) {
        throw StateError('Order is outside the signed-in seller catalog.');
      }

      final productId = (order['productId'] ?? '').toString();
      final rawItems = order['items'];
      if (productId.isEmpty || rawItems is! List || rawItems.length != 1) {
        throw StateError(
          'Order must contain one seller product with its Firestore product ID.',
        );
      }
      final rawItem = rawItems.first;
      if (rawItem is! Map) {
        throw StateError('Order product details are malformed.');
      }
      final item = Map<String, dynamic>.from(rawItem);
      final quantity = item['quantity'];
      if (item['id']?.toString() != productId ||
          quantity is! int ||
          quantity <= 0) {
        throw StateError('Order product ID or quantity is invalid.');
      }

      if (status == 'Cancelled') {
        if (!wasAdjusted || wasRestored) return;
        final productRef = _firestore.collection('products').doc(productId);
        final productSnapshot = await transaction.get(productRef);
        final product = productSnapshot.data();
        if (product == null || product['sellerId'] != seller) {
          throw StateError(
            'Could not find the seller-owned product to restock.',
          );
        }
        final stock = product['stock'];
        if (stock is! int) {
          throw StateError('Product stock is not a whole number.');
        }
        transaction.update(productRef, {
          'stock': stock + quantity,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(orderRef, {
          'inventoryRestored': true,
          'inventoryRestoredAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      if (wasAdjusted) return;
      final productRef = _firestore.collection('products').doc(productId);
      final productSnapshot = await transaction.get(productRef);
      final product = productSnapshot.data();
      if (product == null || product['sellerId'] != seller) {
        throw StateError('Could not find the seller-owned product to deduct.');
      }
      final stock = product['stock'];
      if (stock is! int || stock < quantity) {
        throw StateError('Not enough stock to fulfill this order.');
      }
      transaction.update(productRef, {
        'stock': stock - quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.update(orderRef, {
        'inventoryAdjusted': true,
        'inventoryAdjustedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
