import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../services/store_data_repository.dart';

class CustomerController extends ChangeNotifier {
  CustomerController({StoreDataRepository? repository})
    : _repository = repository ?? StoreDataRepository() {
    _subscription = _repository.watchOrders().listen(
      (snapshot) {
        final orders = snapshot.docs.map(StoreOrder.fromDocument).toList();
        _customers = StoreCustomer.fromOrders(orders);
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
  List<StoreCustomer> _customers = [];
  Object? _error;
  String _query = '';

  String get query => _query;
  Object? get error => _error;
  List<StoreCustomer> get customers => _customers
      .where(
        (customer) =>
            customer.name.toLowerCase().contains(_query.toLowerCase()) ||
            customer.email.toLowerCase().contains(_query.toLowerCase()),
      )
      .toList();

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
