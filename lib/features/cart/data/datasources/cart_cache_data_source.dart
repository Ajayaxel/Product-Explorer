import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_model.dart';

/// Local disk cache contract for offline carts persistence.
abstract interface class CartCacheDataSource {
  Future<void> cacheCarts(List<CartModel> carts);
  Future<List<CartModel>> getCachedCarts();
  Future<void> clear();
}

/// [SharedPreferences]-backed offline cache for previously fetched carts.
class CartCacheDataSourceImpl implements CartCacheDataSource {
  const CartCacheDataSourceImpl();

  static const String _cartsKey = 'cached_dummyjson_carts_v1';

  @override
  Future<void> cacheCarts(List<CartModel> carts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        carts.map((c) => c.toJson()).toList(growable: false),
      );
      await prefs.setString(_cartsKey, encoded);
    } catch (_) {
      // Best-effort offline cache.
    }
  }

  @override
  Future<List<CartModel>> getCachedCarts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cartsKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartModel.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cartsKey);
    } catch (_) {
      // Ignore cleanup errors.
    }
  }
}
