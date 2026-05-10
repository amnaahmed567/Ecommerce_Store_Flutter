// services/api_service.dart
// Demonstrates: REST API, HTTP, async/await, Futures, error handling

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class ApiService {
  // Using FakeStoreAPI as the REST backend
  static const String _baseUrl = 'https://fakestoreapi.com';
  static const Duration _timeout = Duration(seconds: 15);

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();

  // Generic GET request with error handling
  Future<dynamic> _get(String endpoint) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw ApiException(
          'Request failed: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Fetch all products - returns Future<List<Product>>
  Future<List<Product>> fetchProducts() async {
    final data = await _get('/products');
    if (data is List) {
      return data
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  // Fetch products by category
  Future<List<Product>> fetchProductsByCategory(String category) async {
    final data = await _get('/products/category/$category');
    if (data is List) {
      return data
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  // Fetch single product by ID
  Future<Product> fetchProductById(String id) async {
    final data = await _get('/products/$id');
    return Product.fromJson(data as Map<String, dynamic>);
  }

  // Fetch all categories
  Future<List<String>> fetchCategories() async {
    final data = await _get('/products/categories');
    if (data is List) {
      return data.cast<String>();
    }
    return [];
  }

  // Fetch limited products (for home screen)
  Future<List<Product>> fetchLimitedProducts({
    int limit = 10,
    String sort = 'asc',
  }) async {
    final data = await _get('/products?limit=$limit&sort=$sort');
    if (data is List) {
      return data
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  void dispose() => _client.close();
}
