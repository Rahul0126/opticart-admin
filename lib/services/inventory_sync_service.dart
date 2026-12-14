import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'store_data_repository.dart';

/// Applies each seller order's inventory change once while the seller app is
/// connected. The product and order marker are committed atomically.
class InventorySyncService {
  InventorySyncService({StoreDataRepository? repository})
    : _repository = repository ?? StoreDataRepository();

  final StoreDataRepository _repository;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  final Set<String> _processingOrderIds = {};

  void start() {
    if (_subscription != null) return;
    _subscription = _repository.watchOrders().listen(
      (snapshot) {
        for (final order in snapshot.docs) {
          if (_processingOrderIds.contains(order.id)) continue;
          final data = order.data();
          final needsDeduction =
              data['inventoryAdjusted'] != true &&
              (data['status'] ?? 'Processing') != 'Cancelled';
          final needsRestock =
              data['inventoryAdjusted'] == true &&
              data['inventoryRestored'] != true &&
              data['status'] == 'Cancelled';
          if (!needsDeduction && !needsRestock) continue;

          _processingOrderIds.add(order.id);
          unawaited(_reconcile(order.id));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Inventory sync could not read seller orders: $error');
      },
    );
  }

  Future<void> _reconcile(String orderId) async {
    try {
      await _repository.reconcileOrderInventory(orderId);
    } catch (error) {
      debugPrint('Inventory sync failed for order $orderId: $error');
    } finally {
      _processingOrderIds.remove(orderId);
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
