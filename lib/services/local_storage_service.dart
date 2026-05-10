// services/local_storage_service.dart
// Demonstrates: Local Data Persistence (Week 15)

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

class LocalStorageService {
  static const String _cartKey = 'shopwave_cart';
  static const String _ordersKey = 'shopwave_orders';
  static const String _wishlistKey = 'shopwave_wishlist';
  static const String _themeKey = 'shopwave_theme';
  static const String _onboardingKey = 'shopwave_onboarding';

  static SharedPreferences? _prefs;

  static Future<void> _ensureInit() async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
    }
  }

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) throw Exception('LocalStorageService not initialized');
    return _prefs!;
  }

  // ─── Cart ───────────────────────────────────────────────────────────────────

  static Future<void> saveCart(List<CartItem> items) async {
    await _ensureInit();
    final jsonList = items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_cartKey, jsonList);
  }

  static List<CartItem> loadCart() {
    if (_prefs == null) return <CartItem>[];
    final jsonList = prefs.getStringList(_cartKey) ?? [];
    return jsonList.map((json) {
      try {
        return CartItem.fromJson(jsonDecode(json) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }).whereType<CartItem>().toList();
  }

  static Future<void> clearCart() async {
    await prefs.remove(_cartKey);
  }

  // ─── Orders ─────────────────────────────────────────────────────────────────

  static Future<void> saveOrders(List<Order> orders) async {
    await _ensureInit();
    final jsonList = orders.map((o) => jsonEncode(o.toJson())).toList();
    await prefs.setStringList(_ordersKey, jsonList);
  }

  static List<Order> loadOrders() {
    if (_prefs == null) return <Order>[];
    final jsonList = prefs.getStringList(_ordersKey) ?? [];
    return jsonList.map((json) {
      try {
        return Order.fromJson(jsonDecode(json) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }).whereType<Order>().toList();
  }

  // ─── Wishlist ────────────────────────────────────────────────────────────────

  static Future<void> saveWishlist(List<String> productIds) async {
    await _ensureInit();
    await prefs.setStringList(_wishlistKey, productIds);
  }

  static List<String> loadWishlist() {
    if (_prefs == null) return <String>[];
    return prefs.getStringList(_wishlistKey) ?? [];
  }

  // ─── Theme ───────────────────────────────────────────────────────────────────

  static Future<void> saveThemeMode(bool isDark) async {
    await _ensureInit();
    await prefs.setBool(_themeKey, isDark);
  }

  static bool loadThemeMode() {
    if (_prefs == null) return false;
    return prefs.getBool(_themeKey) ?? false;
  }

  // ─── Onboarding ──────────────────────────────────────────────────────────────

  static Future<void> setOnboardingComplete() async {
    await _ensureInit();
    await prefs.setBool(_onboardingKey, true);
  }

  static bool isOnboardingComplete() {
    if (_prefs == null) return false;
    return prefs.getBool(_onboardingKey) ?? false;
  }
}
