import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/core/core.dart';
import 'package:machinetest/features/products/products.dart';

class _MockDioAdapter implements HttpClientAdapter {
  _MockDioAdapter(this._handler);

  final Future<ResponseBody> Function(
    RequestOptions options,
    Future<void>? cancelFuture,
  ) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options, cancelFuture);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ProductRemoteDataSourceImpl (Dio)', () {
    test('calls /products/search?q=phone with pagination and parses results',
        () async {
      late Uri requestedUri;
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          requestedUri = options.uri;
          return ResponseBody.fromString(
            jsonEncode({
              'products': [
                {
                  'id': 101,
                  'title': 'Apple AirPods Max Silver',
                  'category': 'mobile-accessories',
                  'price': 549.99,
                  'rating': 4.8,
                },
              ],
              'total': 23,
              'skip': 0,
              'limit': 10,
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final dataSource = ProductRemoteDataSourceImpl(dio: dio);
      final page = await dataSource.fetchProducts(
        productQuery: const ProductQuery(
          query: 'phone',
          limit: 10,
          skip: 0,
          select: ['title', 'price'],
        ),
      );

      expect(requestedUri.path, '/products/search');
      expect(requestedUri.queryParameters['q'], 'phone');
      expect(requestedUri.queryParameters['limit'], '10');
      expect(requestedUri.queryParameters['skip'], '0');
      expect(requestedUri.queryParameters['select'], 'title,price');
      expect(page.total, 23);
      expect(page.products.first.id, 101);
    });

    test('passes sortBy, order, modifiedAfter, modifiedBefore, and select',
        () async {
      late Uri requestedUri;
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          requestedUri = options.uri;
          return ResponseBody.fromString(
            jsonEncode({
              'products': [
                {
                  'id': 1,
                  'title': 'Essence Mascara',
                  'meta': {'updatedAt': '2026-06-15T10:00:00.000Z'},
                },
              ],
              'total': 1,
              'skip': 10,
              'limit': 10,
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final dataSource = ProductRemoteDataSourceImpl(dio: dio);
      final after = DateTime.utc(2026, 6, 1);
      final page = await dataSource.fetchProducts(
        productQuery: ProductQuery(
          limit: 10,
          skip: 10,
          sortBy: 'title',
          order: ProductSortOrder.asc,
          modifiedAfter: after,
          select: const ['title', 'meta'],
        ),
      );

      expect(requestedUri.path, '/products');
      expect(requestedUri.queryParameters['limit'], '10');
      expect(requestedUri.queryParameters['skip'], '10');
      expect(requestedUri.queryParameters['sortBy'], 'title');
      expect(requestedUri.queryParameters['order'], 'asc');
      expect(
        requestedUri.queryParameters['modifiedAfter'],
        '2026-06-01T00:00:00.000Z',
      );
      expect(requestedUri.queryParameters['select'], 'title,meta');
      expect(page.products.first.updatedAt, DateTime.utc(2026, 6, 15, 10));
    });

    test('calls /products/{id} using ApiEndpoints.productById', () async {
      late Uri requestedUri;
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          requestedUri = options.uri;
          return ResponseBody.fromString(
            jsonEncode({
              'id': 1,
              'title': 'Essence Mascara Lash Princess',
              'description': 'Volumizing mascara',
              'category': 'beauty',
              'price': 9.99,
              'discountPercentage': 10.48,
              'rating': 2.56,
              'stock': 99,
              'brand': 'Essence',
              'thumbnail': 'https://cdn.dummyjson.com/thumb.webp',
              'images': ['https://cdn.dummyjson.com/1.webp'],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final dataSource = ProductRemoteDataSourceImpl(dio: dio);
      final product = await dataSource.fetchProductById(1);

      expect(requestedUri.toString(), ApiEndpoints.productById(1));
      expect(product.id, 1);
      expect(product.brand, 'Essence');
    });

    test('throws RequestCancelledException when CancelToken cancels request',
        () async {
      final token = CancelToken();
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, cancelFuture) async {
          token.cancel('User typed newer query');
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return ResponseBody.fromString(
            '{}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final dataSource = ProductRemoteDataSourceImpl(dio: dio);

      expect(
        () => dataSource.fetchProducts(
          productQuery: const ProductQuery(query: 'phone'),
          cancelToken: token,
        ),
        throwsA(isA<RequestCancelledException>()),
      );
    });
  });
}
