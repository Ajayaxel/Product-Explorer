import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/core/core.dart';
import 'package:machinetest/features/products/products.dart';

class _FakeRemoteDataSource implements ProductRemoteDataSource {
  List<ProductModel> products = const [];
  List<String> categories = const ['beauty', 'fragrances'];
  int totalCount = 0;
  int fetchCalls = 0;
  Object? error;

  @override
  Future<RemoteProductsPage> fetchProducts({
    ProductQuery productQuery = const ProductQuery(),
    CancelToken? cancelToken,
  }) async {
    fetchCalls++;
    if (error != null) throw error!;
    final q = productQuery.normalizedQuery;
    final filtered = q.isEmpty
        ? products
        : products.where((p) => p.title.toLowerCase().contains(q)).toList();
    final end =
        (productQuery.skip + productQuery.limit).clamp(0, filtered.length);
    final slice = productQuery.skip < filtered.length
        ? filtered.sublist(productQuery.skip, end)
        : <ProductModel>[];
    return RemoteProductsPage(
      products: slice,
      total: totalCount > 0 && q.isEmpty ? totalCount : filtered.length,
      skip: productQuery.skip,
    );
  }

  @override
  Future<ProductModel> fetchProductById(
    int id, {
    CancelToken? cancelToken,
  }) async {
    if (error != null) throw error!;
    return products.firstWhere((p) => p.id == id);
  }

  @override
  Future<List<String>> fetchCategories({CancelToken? cancelToken}) async {
    if (error != null) throw error!;
    return categories;
  }
}

class _InMemoryCacheDataSource implements ProductCacheDataSource {
  List<ProductModel> storedProducts = const [];
  List<String> storedCategories = const [];

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    storedProducts = products;
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async => storedProducts;

  @override
  Future<void> cacheCategories(List<String> categories) async {
    storedCategories = categories;
  }

  @override
  Future<List<String>> getCachedCategories() async => storedCategories;

  @override
  Future<void> clear() async {
    storedProducts = const [];
    storedCategories = const [];
  }
}

void main() {
  final sample = ProductModel(
    id: 1,
    title: 'Arctic Shield Jacket',
    description: 'Winter jacket',
    category: 'mens-shirts',
    price: 219.0,
    discountPercentage: 15.0,
    rating: 4.9,
    stock: 12,
    brand: 'NordicWear',
    thumbnail: '',
    images: const [],
    updatedAt: DateTime.utc(2026, 6, 10),
  );

  final sample2 = ProductModel(
    id: 2,
    title: 'FrostGuard Puffer',
    description: 'Warm puffer',
    category: 'mens-shirts',
    price: 199.0,
    discountPercentage: 10.0,
    rating: 4.7,
    stock: 9,
    brand: 'NordicWear',
    thumbnail: '',
    images: const [],
    updatedAt: DateTime.utc(2026, 5, 1),
  );

  group('ProductRepositoryImpl', () {
    test('fetches paginated data, caches it, and filters/sorts offline',
        () async {
      final remote = _FakeRemoteDataSource()
        ..products = [sample, sample2]
        ..totalCount = 2;
      final cache = _InMemoryCacheDataSource();
      final repo = ProductRepositoryImpl(
        remoteDataSource: remote,
        cacheDataSource: cache,
      );

      final page1 = await repo.getProducts(
        productQuery: const ProductQuery(limit: 1, skip: 0),
      );
      expect(page1.isFromCache, isFalse);
      expect(page1.products, [sample]);
      expect(page1.hasMore, isTrue);

      final page2 = await repo.getProducts(
        productQuery: const ProductQuery(limit: 1, skip: 1),
      );
      expect(page2.products, [sample2]);
      expect(page2.hasMore, isFalse);
      expect(cache.storedProducts, [sample, sample2]);

      // Offline fallback supports modifiedAfter + sortBy
      remote.error = const NetworkException('Offline');
      final offlineFiltered = await repo.getProducts(
        productQuery: ProductQuery(
          modifiedAfter: DateTime.utc(2026, 6, 1),
          sortBy: 'price',
          order: ProductSortOrder.asc,
        ),
        forceRefresh: true,
      );
      expect(offlineFiltered.isFromCache, isTrue);
      expect(offlineFiltered.products, [sample]);

      // Offline getProductById also resolves from cached products
      final offlineDetail = await repo.getProductById(2);
      expect(offlineDetail, sample2);
    });

    test('reuses in-memory cache per query+sort+date until TTL or forceRefresh',
        () async {
      var now = DateTime(2026, 1, 1, 12, 0);
      final remote = _FakeRemoteDataSource()..products = [sample, sample2];
      final repo = ProductRepositoryImpl(
        remoteDataSource: remote,
        cacheDataSource: _InMemoryCacheDataSource(),
        memoryCacheTtl: const Duration(minutes: 5),
        clock: () => now,
      );

      await repo.getProducts(
        productQuery: const ProductQuery(
          query: 'Arctic',
          sortBy: 'title',
          order: ProductSortOrder.asc,
        ),
      );
      await repo.getProducts(
        productQuery: const ProductQuery(
          query: 'arctic',
          sortBy: 'title',
          order: ProductSortOrder.asc,
        ),
      );
      expect(remote.fetchCalls, 1);

      // Different sort order hits remote separately
      await repo.getProducts(
        productQuery: const ProductQuery(
          query: 'arctic',
          sortBy: 'title',
          order: ProductSortOrder.desc,
        ),
      );
      expect(remote.fetchCalls, 2);

      // Advance past TTL -> refetches
      now = now.add(const Duration(minutes: 6));
      await repo.getProducts(
        productQuery: const ProductQuery(
          query: 'arctic',
          sortBy: 'title',
          order: ProductSortOrder.asc,
        ),
      );
      expect(remote.fetchCalls, 3);
    });

    test('propagates RequestCancelledFailure without hitting offline cache',
        () async {
      final remote = _FakeRemoteDataSource()
        ..error = const RequestCancelledException();
      final cache = _InMemoryCacheDataSource()..storedProducts = [sample];
      final repo = ProductRepositoryImpl(
        remoteDataSource: remote,
        cacheDataSource: cache,
      );

      expect(
        () => repo.getProducts(
          productQuery: const ProductQuery(query: 'arctic'),
        ),
        throwsA(isA<RequestCancelledFailure>()),
      );
    });

    test('throws NetworkFailure when offline and cache is empty', () async {
      final remote = _FakeRemoteDataSource()
        ..error = const NetworkException('No connection');
      final cache = _InMemoryCacheDataSource();
      final repo = ProductRepositoryImpl(
        remoteDataSource: remote,
        cacheDataSource: cache,
      );

      expect(() => repo.getProducts(), throwsA(isA<NetworkFailure>()));
    });
  });
}
