import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

/// Local cache contract for offline product persistence.
abstract interface class ProductCacheDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheCategories(List<String> categories);
  Future<List<String>> getCachedCategories();
  Future<void> clear();
}

/// [SharedPreferences]-backed offline cache storing fetched DummyJSON products.
class ProductCacheDataSourceImpl implements ProductCacheDataSource {
  const ProductCacheDataSourceImpl();

  static const String _productsKey = 'cached_dummyjson_products_v1';
  static const String _categoriesKey = 'cached_dummyjson_categories_v1';

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        products.map((p) => p.toJson()).toList(growable: false),
      );
      await prefs.setString(_productsKey, encoded);
    } catch (_) {
      // Best-effort offline cache; never block live API data on storage errors.
    }
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_productsKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> cacheCategories(List<String> categories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_categoriesKey, categories);
    } catch (_) {
      // Non-critical metadata cache.
    }
  }

  @override
  Future<List<String>> getCachedCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_categoriesKey) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_productsKey);
      await prefs.remove(_categoriesKey);
    } catch (_) {
      // Ignore cleanup errors if plugin storage is unavailable.
    }
  }
}
