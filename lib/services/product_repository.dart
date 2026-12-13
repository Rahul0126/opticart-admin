import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'cloudinary_image_uploader.dart';

class ProductRepository {
  ProductRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    CloudinaryImageUploader? imageUploader,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _imageUploader = imageUploader ?? const CloudinaryImageUploader();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final CloudinaryImageUploader _imageUploader;
  String get _sellerId =>
      _auth.currentUser?.uid ??
      (throw StateError('Sign in to manage products.'));
  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchProducts() => _products
      .where('sellerId', isEqualTo: _sellerId)
      .snapshots();

  Future<void> addProduct({
    required String name,
    required String brand,
    required String category,
    required String sku,
    required String description,
    required double price,
    required double originalPrice,
    required int stock,
    required Uint8List imageBytes,
    required String imageName,
    required bool active,
    required int returnDays,
    required bool isGenuine,
  }) async {
    final sellerId = _sellerId;
    final image = await _imageUploader.upload(
      bytes: imageBytes,
      fileName: imageName,
    );
    final now = FieldValue.serverTimestamp();
    await _products.add({
      // Keep the admin's canonical fields and also publish the names used by
      // opti_cart's current in-memory product model. The buyer app still needs
      // to read Firestore and adapt price/MRP before these become visible.
      'name': name,
      'title': name,
      'brand': brand,
      'category': category,
      'sku': sku,
      'description': description,
      'price': price,
      'discountPrice': price,
      'originalPrice': originalPrice,
      'stock': stock,
      'imageUrls': [image.url],
      'imageUrl': image.url,
      'imagePublicIds': [image.publicId],
      'imageProvider': 'cloudinary',
      'sellerId': sellerId,
      'active': active,
      'deliveryLabel': 'Free Delivery',
      'returnDays': returnDays,
      'isGenuine': isGenuine,
      'rating': 0.0,
      'reviewCount': 0,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> deleteProduct(String productId) async {
    final document = await _products.doc(productId).get();
    if (!document.exists || document.data()?['sellerId'] != _sellerId) {
      throw StateError('This product does not belong to your account.');
    }
    await _products.doc(productId).delete();
  }
}
