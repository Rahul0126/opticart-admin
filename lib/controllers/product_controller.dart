import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/product_repository.dart';

/// Firestore-backed catalog state for product management screens.
class ProductController extends ChangeNotifier {
  ProductController({ProductRepository? repository})
    : _repository = repository ?? ProductRepository() {
    _subscription = _repository.watchProducts().listen(
      (snapshot) {
        _products = snapshot.docs.map(Product.fromDocument).toList();
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _error = error;
        notifyListeners();
      },
    );
  }

  final ProductRepository _repository;
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;
  List<Product> _products = [];
  Object? _error;
  String _query = '';
  String _category = 'All';

  String get query => _query;
  String get category => _category;
  Object? get error => _error;
  List<Product> get products => _products
      .where(
        (product) =>
            (_category == 'All' || product.category == _category) &&
            product.name.toLowerCase().contains(_query.toLowerCase()),
      )
      .toList();

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void selectCategory(String value) {
    _category = value;
    notifyListeners();
  }

  Future<void> addProduct(
    Product product, {
    required Uint8List imageBytes,
    required String imageName,
  }) => _repository.addProduct(
    name: product.name,
    brand: product.brand,
    category: product.category,
    sku: product.sku,
    description: product.description,
    price: product.price,
    originalPrice: product.originalPrice,
    stock: product.stock,
    imageBytes: imageBytes,
    imageName: imageName,
    active: product.active,
    returnDays: product.returnDays,
    isGenuine: product.isGenuine,
  );

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
