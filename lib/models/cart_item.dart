// models/cart_item.dart

import 'product.dart';

class CartItem {
  final String id;
  final Product product;
  int quantity;
  final String? selectedSize;
  final String? selectedColor;
  final DateTime addedAt;

  CartItem({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.selectedSize,
    this.selectedColor,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  // Total price for this cart item
  double get totalPrice => product.effectivePrice * quantity;

  // Create from JSON (local persistence)
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
      selectedSize: json['selectedSize'] as String?,
      selectedColor: json['selectedColor'] as String?,
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product': product.toJson(),
        'quantity': quantity,
        'selectedSize': selectedSize,
        'selectedColor': selectedColor,
        'addedAt': addedAt.toIso8601String(),
      };

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize,
      selectedColor: selectedColor,
      addedAt: addedAt,
    );
  }
}
