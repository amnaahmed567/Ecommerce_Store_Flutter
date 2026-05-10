// providers/order_provider.dart
// Demonstrates: ChangeNotifier, Streams, async operations

import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/local_storage_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  final _uuid = const Uuid();

  // Stream to broadcast new orders (demonstrates Streams - Week 16)
  final StreamController<Order> _orderStream =
      StreamController<Order>.broadcast();

  Stream<Order> get orderStream => _orderStream.stream;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  bool get hasOrders => _orders.isNotEmpty;

  OrderProvider() {
    _loadFromStorage();
  }

  // Place a new order
  Future<Order?> placeOrder({
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required double subtotal,
    required double shippingFee,
    required double total,
    String paymentMethod = 'Cash on Delivery',
    String userId = 'demo_user',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call to place order
      await Future.delayed(const Duration(seconds: 2));

      final order = Order(
        id: 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}',
        userId: userId,
        items: List.from(items),
        shippingAddress: shippingAddress,
        subtotal: subtotal,
        shippingFee: shippingFee,
        total: total,
        status: OrderStatus.confirmed,
        createdAt: DateTime.now(),
        paymentMethod: paymentMethod,
        trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}',
      );

      _orders.insert(0, order); // Most recent first
      _orderStream.add(order); // Emit to stream

      await LocalStorageService.saveOrders(_orders);

      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('placeOrder failed: $e');
      }
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  void _loadFromStorage() {
    try {
      _orders = LocalStorageService.loadOrders();
      notifyListeners();
    } catch (_) {}
  }

  @override
  void dispose() {
    _orderStream.close();
    super.dispose();
  }
}
