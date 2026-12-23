import 'package:dio/dio.dart';

import '../../../../core/core.dart';
import '../models/cart_model.dart';

/// Paginated payload returned by [CartRemoteDataSource].
class RemoteCartsPage {
  const RemoteCartsPage({
    required this.carts,
    required this.total,
    required this.skip,
  });

  final List<CartModel> carts;
  final int total;
  final int skip;
}

/// Remote data source contract for DummyJSON Carts API.
abstract interface class CartRemoteDataSource {
  Future<RemoteCartsPage> fetchCarts({
    int limit = 10,
    int skip = 0,
    CancelToken? cancelToken,
  });

  Future<CartModel> fetchCartById(int id, {CancelToken? cancelToken});
}

/// Dio HTTP implementation fetching `/carts` and `/carts/{id}`.
class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  CartRemoteDataSourceImpl({Dio? dio})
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
  Future<RemoteCartsPage> fetchCarts({
    int limit = 10,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.parse(ApiEndpoints.carts).replace(
      queryParameters: {'limit': '$limit', 'skip': '$skip'},
    );
    final data = await _getJsonMap(uri, cancelToken: cancelToken);
    final rawList = data['carts'] as List<dynamic>? ?? const [];
    final carts = rawList
        .whereType<Map<String, dynamic>>()
        .map(CartModel.fromJson)
        .toList(growable: false);

    return RemoteCartsPage(
      carts: carts,
      total: (data['total'] as num?)?.toInt() ?? carts.length,
      skip: (data['skip'] as num?)?.toInt() ?? skip,
    );
  }

  @override
  Future<CartModel> fetchCartById(int id, {CancelToken? cancelToken}) async {
    final uri = Uri.parse(ApiEndpoints.cartById(id));
    final data = await _getJsonMap(uri, cancelToken: cancelToken);
    return CartModel.fromJson(data);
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
      if (e.type == DioExceptionType.cancel) {
        throw const RequestCancelledException();
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const NetworkException('Connection timed out. Please try again.');
      }
      if (e.response != null) {
        throw ServerException(
          'Server returned ${e.response?.statusCode}',
          e.response?.statusCode?.toString(),
        );
      }
      throw NetworkException(e.message ?? 'Unable to reach the server.');
    }
  }
}
