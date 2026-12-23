import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/product.dart';
import '../entities/product_query.dart';
import '../repositories/product_repository.dart';

class GetProductsParams extends Equatable {
  const GetProductsParams({
    this.productQuery = const ProductQuery(),
    this.forceRefresh = false,
    this.cancelToken,
  });

  final ProductQuery productQuery;
  final bool forceRefresh;
  final CancelToken? cancelToken;

  @override
  List<Object?> get props => [productQuery, forceRefresh];
}

/// Fetches paginated, sorted, and filtered products from DummyJSON API.
class GetProductsUseCase
    implements UseCase<ProductsResult, GetProductsParams> {
  const GetProductsUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<ProductsResult> call(GetProductsParams params) {
    return _repository.getProducts(
      productQuery: params.productQuery,
      forceRefresh: params.forceRefresh,
      cancelToken: params.cancelToken,
    );
  }
}

/// Fetches full product details by product [id].
class GetProductDetailUseCase implements UseCase<Product, int> {
  const GetProductDetailUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<Product> call(int id) => _repository.getProductById(id);
}
