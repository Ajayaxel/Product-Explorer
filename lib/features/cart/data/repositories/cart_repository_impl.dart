import 'package:dio/dio.dart';

import '../../../../core/core.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_cache_data_source.dart';
import '../datasources/cart_remote_data_source.dart';
import '../models/cart_model.dart';

/// Repository for `/carts` and `/carts/{id}` with memory & offline disk cache.
class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({
    required this._remoteDataSource,
    this._cacheDataSource = const CartCacheDataSourceImpl(),
  });

  final CartRemoteDataSource _remoteDataSource;
  final CartCacheDataSource _cacheDataSource;
  final Map<String, CartsPageResult> _pageCache = {};
  final Map<int, Cart> _detailCache = {};

  @override
  Future<CartsPageResult> getCarts({
    int limit = 10,
    int skip = 0,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final key = '$limit|$skip';
    if (forceRefresh) {
      _pageCache.clear();
      _detailCache.clear();
    } else if (_pageCache.containsKey(key)) {
      return _pageCache[key]!;
    }

    try {
      final page = await _remoteDataSource.fetchCarts(
        limit: limit,
        skip: skip,
        cancelToken: cancelToken,
      );
      final result = CartsPageResult(
        carts: page.carts,
        total: page.total,
        skip: page.skip,
      );
      _pageCache[key] = result;
      await _updateDiskCache(page.carts, append: skip > 0);
      return result;
    } on RequestCancelledException {
      throw const RequestCancelledFailure();
    } on AppException catch (e) {
      if (skip == 0) {
        final cached = await _cacheDataSource.getCachedCarts();
        if (cached.isNotEmpty) {
          return CartsPageResult(carts: cached, total: cached.length, skip: 0);
        }
      }
      if (e is ServerException) throw ServerFailure(e.message);
      throw NetworkFailure(e.message);
    }
  }

  Future<void> _updateDiskCache(
    List<CartModel> newCarts, {
    required bool append,
  }) async {
    if (!append) {
      await _cacheDataSource.cacheCarts(newCarts);
      return;
    }
    final existing = await _cacheDataSource.getCachedCarts();
    final merged = <int, CartModel>{
      for (final c in existing) c.id: c,
      for (final c in newCarts) c.id: c,
    };
    await _cacheDataSource.cacheCarts(merged.values.toList(growable: false));
  }

  @override
  Future<Cart> getCartById(int id, {CancelToken? cancelToken}) async {
    if (_detailCache.containsKey(id)) {
      return _detailCache[id]!;
    }
    try {
      final cart = await _remoteDataSource.fetchCartById(
        id,
        cancelToken: cancelToken,
      );
      _detailCache[id] = cart;
      return cart;
    } on RequestCancelledException {
      throw const RequestCancelledFailure();
    } on AppException catch (e) {
      final cached = await _cacheDataSource.getCachedCarts();
      for (final item in cached) {
        if (item.id == id) return item;
      }
      if (e is ServerException) throw ServerFailure(e.message);
      throw NetworkFailure(e.message);
    }
  }
}
