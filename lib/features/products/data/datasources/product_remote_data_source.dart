import 'package:dio/dio.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product_query.dart';
import '../models/product_model.dart';

/// Paginated response payload returned by [ProductRemoteDataSource].
class RemoteProductsPage {
  const RemoteProductsPage({
    required this.products,
    required this.total,
    required this.skip,
  });

  final List<ProductModel> products;
  final int total;
  final int skip;
}

/// Remote data source contract for the DummyJSON Products API.
abstract interface class ProductRemoteDataSource {
  Future<RemoteProductsPage> fetchProducts({
    ProductQuery productQuery = const ProductQuery(),
    CancelToken? cancelToken,
  });

  Future<ProductModel> fetchProductById(int id, {CancelToken? cancelToken});
  Future<List<String>> fetchCategories({CancelToken? cancelToken});
}

/// Dio HTTP implementation supporting `select`, `sortBy`/`order`,
/// `modifiedAfter`/`modifiedBefore`, pagination, and [CancelToken].
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: AppConstants.apiTimeout,
                receiveTimeout: AppConstants.apiTimeout,
                sendTimeout: AppConstants.apiTimeout,
              ),
            );

  final Dio _dio;

  @override
  Future<RemoteProductsPage> fetchProducts({
    ProductQuery productQuery = const ProductQuery(),
    CancelToken? cancelToken,
  }) async {
    final uri = _buildProductsUri(productQuery);
    final data = await _getJsonMap(uri, cancelToken: cancelToken);
    final list = data['products'] as List<dynamic>? ?? const [];
    final products = list
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList(growable: false);

    return RemoteProductsPage(
      products: products,
      total: (data['total'] as num?)?.toInt() ?? products.length,
      skip: (data['skip'] as num?)?.toInt() ?? productQuery.skip,
    );
  }

  @override
  Future<ProductModel> fetchProductById(
    int id, {
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.parse(ApiEndpoints.productById(id));
    final data = await _getJsonMap(uri, cancelToken: cancelToken);
    return ProductModel.fromJson(data);
  }

  @override
  Future<List<String>> fetchCategories({CancelToken? cancelToken}) async {
    try {
      final response = await _dio.getUri<dynamic>(
        Uri.parse(ApiEndpoints.productCategories),
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data is! List) return const [];
      return data.map((e) => e.toString()).toList(growable: false);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Uri _buildProductsUri(ProductQuery productQuery) {
    final queryParams = productQuery.toQueryParameters();
    if (productQuery.query.trim().isNotEmpty) {
      return Uri.parse(ApiEndpoints.productsSearch).replace(
        queryParameters: queryParams,
      );
    }
    if (productQuery.category.isNotEmpty && productQuery.category != 'all') {
      return Uri.parse(
        ApiEndpoints.productsByCategory(productQuery.category),
      ).replace(queryParameters: queryParams);
    }
    return Uri.parse(ApiEndpoints.products).replace(
      queryParameters: queryParams,
    );
  }

  Future<Map<String, dynamic>> _getJsonMap(
    Uri uri, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.getUri<dynamic>(
        uri,
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format');
      }
      return data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  AppException _mapDioError(DioException e) {
    if (e.type == DioExceptionType.cancel) {
      return const RequestCancelledException();
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkException('Connection timed out. Please try again.');
    }
    if (e.response != null) {
      return ServerException(
        'Server returned ${e.response?.statusCode}',
        e.response?.statusCode?.toString(),
      );
    }
    return NetworkException(e.message ?? 'Unable to reach the server.');
  }
}
