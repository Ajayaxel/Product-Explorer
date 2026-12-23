import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/core/core.dart';
import 'package:machinetest/features/cart/cart.dart';
import 'package:machinetest/features/products/products.dart';

class _MockDioAdapter implements HttpClientAdapter {
  _MockDioAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}

class _FakeCartRepository implements CartRepository {
  final List<Cart> carts = const [
    Cart(
      id: 1,
      userId: 1,
      total: 13037.88,
      discountedTotal: 11510.81,
      totalProducts: 1,
      totalQuantity: 4,
      products: [
        CartItem(
          id: 162,
          title: 'Blue Frock',
          price: 29.99,
          quantity: 4,
          total: 119.96,
          discountPercentage: 12.13,
          discountedTotal: 105.41,
          thumbnail: '',
        ),
      ],
    ),
  ];

  @override
  Future<CartsPageResult> getCarts({
    int limit = 10,
    int skip = 0,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    return CartsPageResult(carts: carts, total: carts.length, skip: skip);
  }

  @override
  Future<Cart> getCartById(int id, {CancelToken? cancelToken}) async =>
      carts.firstWhere((c) => c.id == id);
}

void main() {
  group('CartRemoteDataSourceImpl', () {
    test('calls /carts and /carts/1 using ApiEndpoints', () async {
      final requestedUris = <Uri>[];
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options) async {
          requestedUris.add(options.uri);
          if (options.uri.path == '/carts/1') {
            return ResponseBody.fromString(
              jsonEncode({
                'id': 1,
                'userId': 1,
                'total': 119.96,
                'discountedTotal': 105.41,
                'totalProducts': 1,
                'totalQuantity': 4,
                'products': [
                  {
                    'id': 162,
                    'title': 'Blue Frock',
                    'price': 29.99,
                    'quantity': 4,
                    'total': 119.96,
                    'discountPercentage': 12.13,
                    'discountedTotal': 105.41,
                    'thumbnail': '',
                  },
                ],
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({
              'carts': [
                {
                  'id': 1,
                  'userId': 1,
                  'total': 119.96,
                  'discountedTotal': 105.41,
                  'totalProducts': 1,
                  'totalQuantity': 4,
                  'products': [],
                },
              ],
              'total': 208,
              'skip': 0,
              'limit': 10,
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final ds = CartRemoteDataSourceImpl(dio: dio);
      final page = await ds.fetchCarts(limit: 10, skip: 0);
      final single = await ds.fetchCartById(1);

      expect(requestedUris[0].toString(), '${ApiEndpoints.carts}?limit=10&skip=0');
      expect(requestedUris[1].toString(), ApiEndpoints.cartById(1));
      expect(page.total, 208);
      expect(single.id, 1);
      expect(single.products.first.title, 'Blue Frock');
    });
  });

  group('CartBloc & CartDetailBloc', () {
    const sampleProduct = Product(
      id: 1,
      title: 'Essence Mascara',
      description: 'Mascara',
      category: 'beauty',
      price: 10.0,
      discountPercentage: 10.0,
      rating: 4.5,
      stock: 50,
      brand: 'Essence',
      thumbnail: '',
      images: [],
    );

    test('loads carts, adds product to local bag, and updates quantity',
        () async {
      final bloc = CartBloc(getCarts: GetCartsUseCase(_FakeCartRepository()));

      bloc.add(const CartStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, CartStatus.loaded);
      expect(bloc.state.carts.length, 1);

      bloc.add(const CartProductAdded(sampleProduct));
      bloc.add(const CartProductAdded(sampleProduct));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.localItemCount, 2);
      expect(bloc.state.localSubtotal, closeTo(18.0, 0.01));

      bloc.add(const CartLocalQuantityChanged(productId: 1, delta: -1));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.localItemCount, 1);

      await bloc.close();
    });

    test('CartDetailBloc fetches single cart by id', () async {
      final detailBloc = CartDetailBloc(
        getCartById: GetCartByIdUseCase(_FakeCartRepository()),
      );

      detailBloc.add(const CartDetailRequested(1));
      await Future<void>.delayed(Duration.zero);

      expect(detailBloc.state.status, CartDetailStatus.loaded);
      expect(detailBloc.state.cart?.id, 1);
      expect(detailBloc.state.cart?.products.first.title, 'Blue Frock');

      await detailBloc.close();
    });
  });

  group('CartRepositoryImpl offline fallback', () {
    test('serves previously cached carts when offline', () async {
      final cache = _InMemoryCartCache();
      var shouldThrow = false;
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options) async {
          if (shouldThrow) {
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
              message: 'No internet',
            );
          }
          return ResponseBody.fromString(
            jsonEncode({
              'carts': [
                {
                  'id': 1,
                  'userId': 1,
                  'total': 100.0,
                  'discountedTotal': 90.0,
                  'totalProducts': 1,
                  'totalQuantity': 1,
                  'products': [],
                },
              ],
              'total': 1,
              'skip': 0,
              'limit': 10,
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

      final repo = CartRepositoryImpl(
        remoteDataSource: CartRemoteDataSourceImpl(dio: dio),
        cacheDataSource: cache,
      );

      final online = await repo.getCarts();
      expect(online.carts.length, 1);

      shouldThrow = true;
      final offline = await repo.getCarts(forceRefresh: true);
      expect(offline.carts.length, 1);
      expect(offline.carts.first.id, 1);

      final offlineById = await repo.getCartById(1);
      expect(offlineById.id, 1);
    });
  });
}

class _InMemoryCartCache implements CartCacheDataSource {
  List<CartModel> _carts = const [];

  @override
  Future<void> cacheCarts(List<CartModel> carts) async => _carts = carts;

  @override
  Future<List<CartModel>> getCachedCarts() async => _carts;

  @override
  Future<void> clear() async => _carts = const [];
}
