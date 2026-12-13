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
}
