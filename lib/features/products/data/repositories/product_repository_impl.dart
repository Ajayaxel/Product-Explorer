import 'package:dio/dio.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_cache_data_source.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_model.dart';

final class _QueryCacheEntry {
  const _QueryCacheEntry({required this.result, required this.cachedAt});

  final ProductsResult result;
  final DateTime cachedAt;
}

/// Repository coordinating paginated DummyJSON API calls, `select`, sorting,
/// modified date range filtering, in-memory TTL cache, and offline fallback.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required this._remoteDataSource,
    required this._cacheDataSource,
    this._memoryCacheTtl = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductCacheDataSource _cacheDataSource;
  final Duration _memoryCacheTtl;
  final DateTime Function() _clock;
  final Map<String, _QueryCacheEntry> _memoryCache = {};

  @override
  Future<ProductsResult> getProducts({
    ProductQuery productQuery = const ProductQuery(),
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final cacheKey = productQuery.cacheKey;

    if (forceRefresh) {
      _memoryCache.clear();
    } else {
      final hit = _readValidMemoryCache(cacheKey);
      if (hit != null) return hit;
    }

    try {
      final page = await _remoteDataSource.fetchProducts(
        productQuery: productQuery,
        cancelToken: cancelToken,
      );
      final result = ProductsResult(
        products: page.products,
        total: page.total,
        skip: page.skip,
      );
      _memoryCache[cacheKey] = _QueryCacheEntry(
        result: result,
        cachedAt: _clock(),
      );

      if (productQuery.isDefaultFeed) {
        await _updateDiskCache(page.products, append: productQuery.skip > 0);
      } else if (page.products.isNotEmpty) {
        await _updateDiskCache(page.products, append: true);
      }
      return result;
    } on RequestCancelledException {
      throw const RequestCancelledFailure();
    } on AppException catch (error) {
      if (productQuery.skip > 0) {
        throw NetworkFailure(error.message);
      }
      return _loadFromOfflineCache(
        productQuery: productQuery,
        originalError: error,
      );
    }
  }

  ProductsResult? _readValidMemoryCache(String key) {
    final entry = _memoryCache[key];
    if (entry == null) return null;
    if (_clock().difference(entry.cachedAt) >= _memoryCacheTtl) {
      _memoryCache.remove(key);
      return null;
    }
    return entry.result;
  }

  Future<void> _updateDiskCache(
    List<ProductModel> newItems, {
    required bool append,
  }) async {
    if (!append) {
      await _cacheDataSource.cacheProducts(newItems);
      return;
    }
    final existing = await _cacheDataSource.getCachedProducts();
    final merged = <int, ProductModel>{
      for (final item in existing) item.id: item,
      for (final item in newItems) item.id: item,
    };
    await _cacheDataSource.cacheProducts(merged.values.toList(growable: false));
  }

  @override
  Future<Product> getProductById(int id, {CancelToken? cancelToken}) async {
    try {
      return await _remoteDataSource.fetchProductById(
        id,
        cancelToken: cancelToken,
      );
    } on RequestCancelledException {
      throw const RequestCancelledFailure();
    } on AppException catch (error) {
      final cached = await _cacheDataSource.getCachedProducts();
      for (final item in cached) {
        if (item.id == id) return item;
      }
      if (error is ServerException) {
        throw ServerFailure(error.message);
      }
      throw NetworkFailure(error.message);
    }
  }

  @override
  Future<List<String>> getCategories({CancelToken? cancelToken}) async {
    try {
      final categories =
          await _remoteDataSource.fetchCategories(cancelToken: cancelToken);
      await _cacheDataSource.cacheCategories(categories);
      return categories;
    } on AppException {
      return _cacheDataSource.getCachedCategories();
    }
  }

  @override
  Future<void> clearCache() async {
    _memoryCache.clear();
    await _cacheDataSource.clear();
  }

  Future<ProductsResult> _loadFromOfflineCache({
    required ProductQuery productQuery,
    required AppException originalError,
  }) async {
    final cached = await _cacheDataSource.getCachedProducts();
    if (cached.isEmpty) {
      if (originalError is ServerException) {
        throw ServerFailure(originalError.message);
      }
      throw const NetworkFailure(
        'No internet connection and no cached products available.',
      );
    }

    final q = productQuery.normalizedQuery;
    final filtered = cached.where((p) {
      final matchesCategory =
          productQuery.category == 'all' || p.category == productQuery.category;
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      final matchesAfter = productQuery.modifiedAfter == null ||
          (p.updatedAt != null &&
              !p.updatedAt!.isBefore(productQuery.modifiedAfter!));
      final matchesBefore = productQuery.modifiedBefore == null ||
          (p.updatedAt != null &&
              !p.updatedAt!.isAfter(productQuery.modifiedBefore!));
      return matchesCategory && matchesQuery && matchesAfter && matchesBefore;
    }).toList();

    _applyOfflineSort(filtered, productQuery.sortBy, productQuery.order);

    return ProductsResult(
      products: filtered,
      total: filtered.length,
      isFromCache: true,
    );
  }

  void _applyOfflineSort(
    List<ProductModel> items,
    String? sortBy,
    ProductSortOrder? order,
  ) {
    if (sortBy == null || sortBy.isEmpty) return;
    final dir = order == ProductSortOrder.desc ? -1 : 1;
    items.sort((a, b) {
      return switch (sortBy) {
        'title' => a.title.compareTo(b.title) * dir,
        'price' => a.price.compareTo(b.price) * dir,
        'rating' => a.rating.compareTo(b.rating) * dir,
        _ => 0,
      };
    });
  }
}
