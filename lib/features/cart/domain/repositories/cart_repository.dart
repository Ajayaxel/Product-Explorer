import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../entities/cart.dart';

/// Paginated carts response from DummyJSON `/carts`.
class CartsPageResult extends Equatable {
  const CartsPageResult({
    required this.carts,
    this.total = 0,
    this.skip = 0,
  });

  final List<Cart> carts;
  final int total;
  final int skip;

  bool get hasMore => (skip + carts.length) < total;

  @override
  List<Object?> get props => [carts, total, skip];
}

/// Domain repository contract for DummyJSON carts endpoints.
abstract interface class CartRepository {
  Future<CartsPageResult> getCarts({
    int limit = 10,
    int skip = 0,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<Cart> getCartById(int id, {CancelToken? cancelToken});
}
