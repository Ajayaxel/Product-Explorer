import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../entities/product.dart';
import '../entities/product_query.dart';

/// Result wrapper carrying fetched products, pagination metadata, and cache state.
class ProductsResult extends Equatable {
  const ProductsResult({
    required this.products,
    this.total = 0,
    this.skip = 0,
    this.isFromCache = false,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final bool isFromCache;

  bool get hasMore => !isFromCache && (skip + products.length) < total;

  @override
  List<Object?> get props => [products, total, skip, isFromCache];
}

/// Domain repository contract for paginated, sortable, date-filterable,
/// cancellable, and cached products.
abstract interface class ProductRepository {
  Future<ProductsResult> getProducts({
    ProductQuery productQuery = const ProductQuery(),
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<Product> getProductById(int id, {CancelToken? cancelToken});
  Future<List<String>> getCategories({CancelToken? cancelToken});
  Future<void> clearCache();
}
