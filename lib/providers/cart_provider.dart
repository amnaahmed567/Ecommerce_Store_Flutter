// providers/cart_provider.dart
// Demonstrates: ChangeNotifier, Local Persistence, State Management

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/local_storage_service.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  final _uuid = const Uuid();

  CartProvider() {
    _loadFromStorage();
  }

  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get shippingFee => subtotal > 50 ? 0.0 : 5.99;

  double get total => subtotal + shippingFee;

  bool get isEmpty => _items.isEmpty;

  bool isInCart(String productId) =>
      _items.any((item) => item.product.id == productId);

  CartItem? getItem(String productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId);
    } catch (_) {
      return null;
    }
  }

  // Add product to cart
  void addItem(Product product, {String? size, String? color, int quantity = 1}) {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex != -1) {
      // Item already in cart — increment quantity
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + quantity,
      );
    } else {
      _items.add(CartItem(
        id: _uuid.v4(),
        product: product,
        quantity: quantity,
        selectedSize: size,
        selectedColor: color,
      ));
    }

    _persist();
    notifyListeners();
  }

  // Remove from cart
  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    _persist();
    notifyListeners();
  }

  // Update quantity
  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      _persist();
      notifyListeners();
    }
  }

  void incrementQuantity(String productId) {
    final item = getItem(productId);
    if (item != null) updateQuantity(productId, item.quantity + 1);
  }

  void decrementQuantity(String productId) {
    final item = getItem(productId);
    if (item != null) updateQuantity(productId, item.quantity - 1);
  }

  // Clear cart (after order placed)
  Future<void> clearCart() async {
    _items.clear();
    await LocalStorageService.clearCart();
    notifyListeners();
  }

  // Persist to local storage
  Future<void> _persist() async {
    await LocalStorageService.saveCart(_items);
  }

  // Load from local storage on startup
  void _loadFromStorage() {
    try {
      final saved = LocalStorageService.loadCart();
      _items.addAll(saved);
      notifyListeners();
    } catch (_) {
      // First run - no saved cart
    }
  }
}
