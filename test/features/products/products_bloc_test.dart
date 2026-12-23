import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/core/core.dart';
import 'package:machinetest/features/products/products.dart';

class _FakeProductRepository implements ProductRepository {
  List<Product> products = const [];
  List<String> categories = const ['beauty', 'laptops'];
  bool isOffline = false;
  Failure? failure;
  int getProductsCalls = 0;
  final List<ProductQuery> recordedQueries = [];
  final List<CancelToken?> recordedTokens = [];
  Completer<ProductsResult>? pendingSearchGate;

  @override
  Future<ProductsResult> getProducts({
    ProductQuery productQuery = const ProductQuery(),
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    getProductsCalls++;
    recordedQueries.add(productQuery);
    recordedTokens.add(cancelToken);

    if (pendingSearchGate != null && productQuery.query == 'slow') {
      final res = await pendingSearchGate!.future;
      if (cancelToken?.isCancelled ?? false) {
        throw const RequestCancelledFailure();
      }
      return res;
    }

    if (failure != null) throw failure!;
    final q = productQuery.normalizedQuery;
    final filtered = products.where((p) {
      final catOk =
          productQuery.category == 'all' || p.category == productQuery.category;
      final qOk = q.isEmpty || p.title.toLowerCase().contains(q);
      final afterOk = productQuery.modifiedAfter == null ||
          (p.updatedAt != null &&
              !p.updatedAt!.isBefore(productQuery.modifiedAfter!));
      return catOk && qOk && afterOk;
    }).toList();

    if (productQuery.sortBy == 'price') {
      final dir = productQuery.order == ProductSortOrder.desc ? -1 : 1;
      filtered.sort((a, b) => a.price.compareTo(b.price) * dir);
    } else if (productQuery.sortBy == 'title') {
      final dir = productQuery.order == ProductSortOrder.desc ? -1 : 1;
      filtered.sort((a, b) => a.title.compareTo(b.title) * dir);
    }

    final end =
        (productQuery.skip + productQuery.limit).clamp(0, filtered.length);
    final slice = productQuery.skip < filtered.length
        ? filtered.sublist(productQuery.skip, end)
        : <Product>[];
    return ProductsResult(
      products: slice,
      total: filtered.length,
      skip: productQuery.skip,
      isFromCache: isOffline,
    );
  }

  @override
  Future<Product> getProductById(int id, {CancelToken? cancelToken}) async =>
      products.firstWhere((p) => p.id == id);

  @override
  Future<List<String>> getCategories({CancelToken? cancelToken}) async =>
      categories;

  @override
  Future<void> clearCache() async {}
}

void main() {
  final items = List.generate(
    14,
    (index) => Product(
      id: index + 1,
      title: index == 0 ? 'Essence Mascara' : 'ProBook Laptop ${index + 1}',
      description: 'Description ${index + 1}',
      category: index == 0 ? 'beauty' : 'laptops',
      price: index == 0 ? 9.99 : 99.0 + index,
      discountPercentage: 10.0,
      rating: 4.5,
      stock: 50,
      brand: index == 0 ? 'Essence' : 'HP',
      thumbnail: '',
      images: const [],
      updatedAt: index == 0
          ? DateTime.utc(2026, 6, 15)
          : DateTime.utc(2026, 4, 1),
    ),
  );

  group('ProductsBloc optimization', () {
    test('loads first page with select fields, avoids duplicate start, and paginates',
        () async {
      final repo = _FakeProductRepository()..products = items;
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
        searchDebounce: const Duration(milliseconds: 20),
      );

      bloc.add(const ProductsStarted());
      bloc.add(const ProductsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(repo.getProductsCalls, 1);
      expect(repo.recordedQueries.first.select, ProductQuery.listingSelect);
      expect(bloc.state.status, ProductsStatus.loaded);
      expect(bloc.state.products.length, 10);
      expect(bloc.state.hasMore, isTrue);

      bloc.add(const ProductsLoadMoreRequested());
      bloc.add(const ProductsLoadMoreRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(repo.getProductsCalls, 2);
      expect(bloc.state.products.length, 14);
      expect(bloc.state.hasMore, isFalse);

      await bloc.close();
    });

    test('applies sortBy/order and modifiedAfter via ProductsFilterChanged',
        () async {
      final repo = _FakeProductRepository()..products = items.take(4).toList();
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
      );

      bloc.add(const ProductsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final cutoff = DateTime.utc(2026, 6, 1);
      bloc.add(
        ProductsFilterChanged(
          sortBy: 'title',
          order: ProductSortOrder.asc,
          modifiedAfter: cutoff,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(repo.recordedQueries.last.sortBy, 'title');
      expect(repo.recordedQueries.last.order, ProductSortOrder.asc);
      expect(repo.recordedQueries.last.modifiedAfter, cutoff);
      expect(bloc.state.products.length, 1);
      expect(bloc.state.products.first.title, 'Essence Mascara');

      await bloc.close();
    });

    test('debounces typing, enforces min 2 chars, and prevents duplicate search',
        () async {
      final repo = _FakeProductRepository()..products = items.take(4).toList();
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
        searchDebounce: const Duration(milliseconds: 50),
      );

      bloc.add(const ProductsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.getProductsCalls, 1);

      // 1-char query does not trigger API
      bloc.add(const ProductsSearchChanged('p'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(repo.getProductsCalls, 1);

      // Rapid typing fires only final query after debounce
      bloc.add(const ProductsSearchChanged('pr'));
      bloc.add(const ProductsSearchChanged('pro'));
      bloc.add(const ProductsSearchChanged('probook'));
      await Future<void>.delayed(const Duration(milliseconds: 90));

      expect(repo.getProductsCalls, 2);
      expect(repo.recordedQueries.last.query, 'probook');
      expect(bloc.state.products.length, 3);

      // Duplicate identical query is skipped
      bloc.add(const ProductsSearchChanged('probook'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(repo.getProductsCalls, 2);

      await bloc.close();
    });

    test('cancels previous ongoing search when newer search starts', () async {
      final gate = Completer<ProductsResult>();
      final repo = _FakeProductRepository()
        ..products = items.take(4).toList()
        ..pendingSearchGate = gate;
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
        searchDebounce: const Duration(milliseconds: 20),
      );

      bloc.add(const ProductsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(const ProductsSearchChanged('slow'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final slowToken = repo.recordedTokens.last;
      expect(slowToken?.isCancelled, isFalse);

      bloc.add(const ProductsSearchChanged('Essence'));
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(slowToken?.isCancelled, isTrue);
      expect(bloc.state.products.length, 1);
      expect(bloc.state.products.first.title, 'Essence Mascara');

      gate.complete(
        ProductsResult(products: items, total: items.length, skip: 0),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.products.length, 1);
      expect(bloc.state.products.first.title, 'Essence Mascara');

      await bloc.close();
    });

    test('preserves products while searching and handles empty/error/retry',
        () async {
      final repo = _FakeProductRepository()..products = items.take(2).toList();
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
        searchDebounce: const Duration(milliseconds: 20),
      );

      bloc.add(const ProductsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(const ProductsSearchChanged('nonexistent'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, ProductsStatus.empty);

      bloc.add(const ProductsSearchCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.status, ProductsStatus.loaded);
      expect(bloc.state.products.length, 2);

      repo.failure = const NetworkFailure('Offline');
      bloc.add(const ProductsRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.status, ProductsStatus.failure);

      repo.failure = null;
      bloc.add(const ProductsRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.status, ProductsStatus.loaded);

      await bloc.close();
    });

    test('toggles favorites and increments cart count', () async {
      final repo = _FakeProductRepository()..products = items.take(2).toList();
      final bloc = ProductsBloc(
        getProducts: GetProductsUseCase(repo),
        repository: repo,
      );

      bloc.add(const ProductsStarted());
      await Future<void>.delayed(Duration.zero);

      bloc.add(const ProductFavoriteToggled(1));
      bloc.add(const ProductAddedToCart(1));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.favoritesCount, 1);
      expect(bloc.state.cartCount, 1);

      await bloc.close();
    });
  });

  group('ProductDetailBloc', () {
    test('loads product details by id from GetProductDetailUseCase', () async {
      final repo = _FakeProductRepository()..products = items.take(2).toList();
      final detailBloc = ProductDetailBloc(
        getProductDetail: GetProductDetailUseCase(repo),
      );

      detailBloc.add(const ProductDetailRequested(2));
      await Future<void>.delayed(Duration.zero);

      expect(detailBloc.state.status, ProductDetailStatus.loaded);
      expect(detailBloc.state.product?.id, 2);
      expect(detailBloc.state.product?.title, 'ProBook Laptop 2');

      await detailBloc.close();
    });
  });
}
