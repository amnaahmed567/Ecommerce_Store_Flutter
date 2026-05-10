// providers/wishlist_provider.dart

import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/local_storage_service.dart';

class WishlistProvider extends ChangeNotifier {
  final List<Product> _items = [];

  WishlistProvider() {
    // Load wishlist IDs are tracked, actual products loaded separately
  }

  List<Product> get items => List.unmodifiable(_items);
  int get count => _items.length;
  bool get isEmpty => _items.isEmpty;

  bool isInWishlist(String productId) =>
      _items.any((p) => p.id == productId);

  void toggleWishlist(Product product) {
    if (isInWishlist(product.id)) {
      _items.removeWhere((p) => p.id == product.id);
    } else {
      _items.add(product);
    }
    _persist();
    notifyListeners();
  }

  void removeFromWishlist(String productId) {
    _items.removeWhere((p) => p.id == productId);
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await LocalStorageService.saveWishlist(_items.map((p) => p.id).toList());
  }
}
