// models/product.dart
// Dart model class demonstrating OOP, null safety, and JSON serialization

class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final double? discountPrice;
  final String category;
  final String imageUrl;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final int stock;
  final bool isFeatured;
  final List<String> tags;
  final String brand;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.category,
    required this.imageUrl,
    this.images = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.stock = 0,
    this.isFeatured = false,
    this.tags = const [],
    this.brand = '',
  });

  // Null-safe getter for discount percentage
  double? get discountPercent {
    if (discountPrice == null) return null;
    return ((price - discountPrice!) / price * 100).roundToDouble();
  }

  // Effective price (null-safe)
  double get effectivePrice => discountPrice ?? price;

  bool get isOnSale => discountPrice != null && discountPrice! < price;

  bool get isInStock => stock > 0;

  // Factory constructor for JSON deserialization (from API response)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Unknown Product',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble(),
      category: json['category'] as String? ?? 'Uncategorized',
      imageUrl: json['image'] as String? ?? json['imageUrl'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
      rating: (json['rating'] is Map
              ? (json['rating'] as Map)['rate']
              : json['rating'] as num?)
          ?.toDouble() ??
          0.0,
      reviewCount: json['rating'] is Map
          ? (json['rating'] as Map)['count'] as int? ?? 0
          : json['reviewCount'] as int? ?? 0,
      stock: json['stock'] as int? ?? 10,
      isFeatured: json['isFeatured'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      brand: json['brand'] as String? ?? '',
    );
  }

  // Serialization to JSON (for Firestore / local storage)
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'discountPrice': discountPrice,
        'category': category,
        'imageUrl': imageUrl,
        'images': images,
        'rating': rating,
        'reviewCount': reviewCount,
        'stock': stock,
        'isFeatured': isFeatured,
        'tags': tags,
        'brand': brand,
      };

  // copyWith pattern (immutable update)
  Product copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    double? discountPrice,
    String? category,
    String? imageUrl,
    List<String>? images,
    double? rating,
    int? reviewCount,
    int? stock,
    bool? isFeatured,
    List<String>? tags,
    String? brand,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      stock: stock ?? this.stock,
      isFeatured: isFeatured ?? this.isFeatured,
      tags: tags ?? this.tags,
      brand: brand ?? this.brand,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product(id: $id, title: $title, price: $price)';
}
