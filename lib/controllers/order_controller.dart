import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../services/store_data_repository.dart';

class OrderController extends ChangeNotifier {
  OrderController({StoreDataRepository? repository})
    : _repository = repository ?? StoreDataRepository() {
    _subscription = _repository.watchOrders().listen(
      (snapshot) {
        _orders = StoreOrder.newestFirst(
          snapshot.docs.map(StoreOrder.fromDocument),
        );
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _error = error;
        notifyListeners();
      },
    );
  }

  final StoreDataRepository _repository;
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;
  List<StoreOrder> _orders = [];
  Object? _error;
  String _filter = 'All orders';

  String get filter => _filter;
  Object? get error => _error;
  List<StoreOrder> get filteredOrders => _filter == 'All orders'
      ? _orders
      : _orders.where((order) => order.status == _filter).toList();

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  Future<void> advance(StoreOrder order) => _repository.updateOrderStatus(
    order.documentId,
    order.status == 'Processing' ? 'Shipped' : 'Delivered',
  );

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
