// providers/product_provider.dart
// Demonstrates: ChangeNotifier, REST API (Week 15), Streams (Week 14/16), State Management

import 'package:flutter/foundation.dart';
import 'dart:async';
import '../models/product.dart';
import '../services/api_service.dart';

enum LoadingStatus { idle, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State variables
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _sortBy = 'default';
  LoadingStatus _status = LoadingStatus.idle;
  String? _errorMessage;
  Product? _selectedProduct;

  // Stream controller for search (demonstrates Streams - Week 14/16)
  final StreamController<String> _searchController =
      StreamController<String>.broadcast();
  late StreamSubscription<String> _searchSubscription;

  // Getters
  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _allProducts;
  List<Product> get featuredProducts =>
      _allProducts.where((p) => p.isFeatured || p.rating >= 4.0).take(6).toList();
  List<Product> get newArrivals => _allProducts.take(8).toList();
  List<String> get categories => ['All', ..._categories];
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  LoadingStatus get status => _status;
  String? get errorMessage => _errorMessage;
  Product? get selectedProduct => _selectedProduct;
  bool get isLoading => _status == LoadingStatus.loading;

  ProductProvider() {
    _initSearchStream();
    fetchProducts();
  }

  // Stream-based search with debounce (demonstrates Streams)
  void _initSearchStream() {
    _searchSubscription = _searchController.stream
        .distinct() // Only emit when value changes
        .listen((query) {
      _searchQuery = query;
      _applyFilters();
    });
  }

  // Fetch products from REST API (demonstrates async/await, Futures)
  Future<void> fetchProducts() async {
    _status = LoadingStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Parallel API calls using Future.wait (demonstrates Futures)
      final results = await Future.wait([
        _apiService.fetchProducts(),
        _apiService.fetchCategories(),
      ]);

      _allProducts = results[0] as List<Product>;
      _categories = results[1] as List<String>;

      // Mark some as featured
      for (int i = 0; i < _allProducts.length; i++) {
        if (i % 3 == 0) {
          _allProducts[i] = _allProducts[i].copyWith(
            isFeatured: true,
            stock: 10 + (i * 3),
          );
        }
      }

      _applyFilters();
      _status = LoadingStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LoadingStatus.error;
      // Load mock data as fallback
      _loadMockProducts();
    }

    notifyListeners();
  }

  // Filter & sort logic
  void _applyFilters() {
    List<Product> result = List.from(_allProducts);

    // Category filter
    if (_selectedCategory != 'All') {
      result = result
          .where((p) =>
              p.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((p) {
        return p.title.toLowerCase().contains(query) ||
            p.description.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query) ||
            p.brand.toLowerCase().contains(query);
      }).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'price_asc':
        result.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case 'price_desc':
        result.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case 'rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'name':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    _filteredProducts = result;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSearch(String query) {
    _searchController.add(query);
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
  }

  void setSelectedProduct(Product? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  // Load mock products when API fails (offline support)
  void _loadMockProducts() {
    _allProducts = List.generate(12, (i) {
      final cats = ['electronics', "men's clothing", "women's clothing", 'jewelery'];
      return Product(
        id: 'mock_$i',
        title: 'Product ${i + 1}',
        description: 'A great product with amazing features.',
        price: 10.0 + (i * 8.5),
        discountPrice: i % 3 == 0 ? (8.0 + (i * 6.0)) : null,
        category: cats[i % cats.length],
        imageUrl: 'https://fakestoreapi.com/img/placeholder.jpg',
        rating: 3.0 + (i % 2 * 1.5),
        reviewCount: 10 + (i * 7),
        stock: 5 + i,
        isFeatured: i % 3 == 0,
      );
    });
    _categories = ['electronics', "men's clothing", "women's clothing", 'jewelery'];
    _applyFilters();
    _status = LoadingStatus.loaded;
  }

  @override
  void dispose() {
    _searchSubscription.cancel();
    _searchController.close();
    super.dispose();
  }
}
