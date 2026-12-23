import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/cart.dart';
import '../repositories/cart_repository.dart';

class GetCartsParams extends Equatable {
  const GetCartsParams({
    this.limit = 10,
    this.skip = 0,
    this.forceRefresh = false,
    this.cancelToken,
  });

  final int limit;
  final int skip;
  final bool forceRefresh;
  final CancelToken? cancelToken;

  @override
  List<Object?> get props => [limit, skip, forceRefresh];
}

class GetCartsUseCase implements UseCase<CartsPageResult, GetCartsParams> {
  const GetCartsUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<CartsPageResult> call(GetCartsParams params) {
    return _repository.getCarts(
      limit: params.limit,
      skip: params.skip,
      forceRefresh: params.forceRefresh,
      cancelToken: params.cancelToken,
    );
  }
}

class GetCartByIdUseCase implements UseCase<Cart, int> {
  const GetCartByIdUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Cart> call(int id) => _repository.getCartById(id);
}
