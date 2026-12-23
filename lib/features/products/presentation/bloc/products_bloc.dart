import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_products_usecase.dart';
import 'products_event.dart';
import 'products_state.dart';

EventTransformer<E> _debounceRestartable<E>(Duration duration) {
  return (events, mapper) {
    final debounced = events.transform(
      StreamTransformer<E, E>.fromBind((stream) {
        late final StreamController<E> controller;
        Timer? timer;
        StreamSubscription<E>? sub;
        controller = StreamController<E>(
          onListen: () {
            sub = stream.listen(
              (event) {
                timer?.cancel();
                timer = Timer(duration, () {
                  if (!controller.isClosed) controller.add(event);
                });
              },
              onError: controller.addError,
              onDone: () {
                timer?.cancel();
                controller.close();
              },
            );
          },
          onCancel: () {
            timer?.cancel();
            return sub?.cancel();
          },
        );
        return controller.stream;
      }),
    );
    return restartable<E>().call(debounced, mapper);
  };
}

/// Manages debounced, cancellable search, sorting, modified-date filtering,
/// memory/disk caching, and pagination.
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc({
    required this._getProducts,
    required this._repository,
    Duration searchDebounce = const Duration(milliseconds: 500),
  }) : super(const ProductsState()) {
    on<ProductsStarted>(_onStarted, transformer: droppable());
    on<ProductsRefreshed>(_onRefreshed, transformer: restartable());
    on<ProductsLoadMoreRequested>(_onLoadMore, transformer: droppable());
    on<ProductsCategoryChanged>(_onCategoryChanged, transformer: restartable());
    on<ProductsFilterChanged>(_onFilterChanged, transformer: restartable());
    on<ProductsSearchChanged>(
      _onSearchChanged,
      transformer: _debounceRestartable(searchDebounce),
    );
    on<ProductsSearchSubmitted>(_onSearchSubmitted, transformer: restartable());
    on<ProductsSearchCleared>(_onSearchCleared, transformer: restartable());
    on<ProductFavoriteToggled>(_onFavoriteToggled);
    on<ProductHighlightedChanged>(_onHighlightedChanged);
    on<ProductAddedToCart>(_onAddedToCart);
    on<ProductsCacheCleared>(_onCacheCleared);
  }

  static const int pageSize = 10;
  static const int minSearchLength = 2;

  final GetProductsUseCase _getProducts;
  final ProductRepository _repository;

  CancelToken? _activeSearchToken;
  CancelToken? _activePaginationToken;
  String? _inFlightSearchKey;
  String? _inFlightPageKey;

  @override
  Future<void> close() {
    _cancelSearchToken();
    _cancelPaginationToken();
    return super.close();
  }

  void _cancelSearchToken() {
    if (_activeSearchToken != null && !_activeSearchToken!.isCancelled) {
      _activeSearchToken!.cancel('Superseded by newer request');
    }
    _activeSearchToken = null;
    _inFlightSearchKey = null;
  }

  void _cancelPaginationToken() {
    if (_activePaginationToken != null &&
        !_activePaginationToken!.isCancelled) {
      _activePaginationToken!.cancel('Pagination cancelled');
    }
    _activePaginationToken = null;
    _inFlightPageKey = null;
  }

  Future<void> _onStarted(
    ProductsStarted event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status == ProductsStatus.loaded && state.products.isNotEmpty) {
      return;
    }
    emit(state.copyWith(status: ProductsStatus.loading));
    final categories = await _loadCategories();
    await _fetchFirstPage(
      emit,
      productQuery: state.buildQuery(limit: pageSize, skip: 0),
      categories: categories,
    );
  }

  Future<void> _onRefreshed(
    ProductsRefreshed event,
    Emitter<ProductsState> emit,
  ) async {
    _cancelSearchToken();
    _cancelPaginationToken();
    emit(state.copyWith(status: ProductsStatus.loading, isSearching: false));
    final categories = state.categories.length <= 1
        ? await _loadCategories()
        : state.categories;
    await _fetchFirstPage(
      emit,
      productQuery: state.buildQuery(limit: pageSize, skip: 0),
      categories: categories,
      forceRefresh: true,
    );
  }

  Future<void> _onLoadMore(
    ProductsLoadMoreRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isSearching ||
        state.isOffline ||
        state.status != ProductsStatus.loaded) {
      return;
    }

    final nextQuery = state.buildQuery(
      limit: pageSize,
      skip: state.products.length,
    );
    final pageKey = nextQuery.cacheKey;
    if (_inFlightPageKey == pageKey) return;

    _inFlightPageKey = pageKey;
    final token = CancelToken();
    _activePaginationToken = token;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final result = await _getProducts(
        GetProductsParams(productQuery: nextQuery, cancelToken: token),
      );
      if (token.isCancelled || emit.isDone) return;

      final existingIds = state.products.map((p) => p.id).toSet();
      final nextBatch = result.products
          .where((p) => !existingIds.contains(p.id))
          .toList(growable: false);
      final combined = _applyFavorites(
        [...state.products, ...nextBatch],
        state.favoriteIds,
      );
      emit(
        state.copyWith(
          products: combined,
          total: result.total,
          hasMore: combined.length < result.total && nextBatch.isNotEmpty,
          isLoadingMore: false,
        ),
      );
    } on RequestCancelledFailure {
      if (!emit.isDone) emit(state.copyWith(isLoadingMore: false));
    } catch (_) {
      if (!emit.isDone) emit(state.copyWith(isLoadingMore: false));
    } finally {
      if (_activePaginationToken == token) {
        _activePaginationToken = null;
        _inFlightPageKey = null;
      }
    }
  }

  Future<void> _onCategoryChanged(
    ProductsCategoryChanged event,
    Emitter<ProductsState> emit,
  ) async {
    if (event.category == state.selectedCategory &&
        state.searchQuery.isEmpty &&
        !state.hasActiveFilters &&
        state.status == ProductsStatus.loaded &&
        !state.isOffline) {
      return;
    }

    _cancelSearchToken();
    _cancelPaginationToken();
    final isResetAll = event.category == 'all';
    final nextState = state.copyWith(
      status: state.products.isEmpty ? ProductsStatus.loading : state.status,
      isSearching: state.products.isNotEmpty,
      selectedCategory: event.category,
      searchQuery: '',
      clearSort: isResetAll,
      clearDateRange: isResetAll,
    );
    emit(nextState);
    await _fetchFirstPage(
      emit,
      productQuery: nextState.buildQuery(limit: pageSize, skip: 0),
      preserveList: true,
    );
  }

  Future<void> _onFilterChanged(
    ProductsFilterChanged event,
    Emitter<ProductsState> emit,
  ) async {
    if (event.sortBy == state.sortBy &&
        event.order == state.sortOrder &&
        event.modifiedAfter == state.modifiedAfter &&
        event.modifiedBefore == state.modifiedBefore &&
        state.status == ProductsStatus.loaded &&
        !state.isOffline) {
      return;
    }

    _cancelSearchToken();
    _cancelPaginationToken();
    final nextState = state.copyWith(
      isSearching: state.products.isNotEmpty,
      sortBy: event.sortBy,
      sortOrder: event.order,
      modifiedAfter: event.modifiedAfter,
      modifiedBefore: event.modifiedBefore,
      clearSort: event.sortBy == null,
      clearDateRange:
          event.modifiedAfter == null && event.modifiedBefore == null,
    );
    emit(nextState);
    await _fetchFirstPage(
      emit,
      productQuery: nextState.buildQuery(limit: pageSize, skip: 0),
      preserveList: true,
    );
  }

  Future<void> _onSearchChanged(
    ProductsSearchChanged event,
    Emitter<ProductsState> emit,
  ) async {
    await _executeSearch(event.query, emit);
  }

  Future<void> _onSearchSubmitted(
    ProductsSearchSubmitted event,
    Emitter<ProductsState> emit,
  ) async {
    await _executeSearch(event.query, emit);
  }

  Future<void> _onSearchCleared(
    ProductsSearchCleared event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.searchQuery.isEmpty && state.status == ProductsStatus.loaded) {
      return;
    }
    _cancelSearchToken();
    _cancelPaginationToken();
    final nextState = state.copyWith(
      isSearching: state.products.isNotEmpty,
      searchQuery: '',
    );
    emit(nextState);
    await _fetchFirstPage(
      emit,
      productQuery: nextState.buildQuery(limit: pageSize, skip: 0),
      preserveList: true,
    );
  }

  Future<void> _executeSearch(
    String rawQuery,
    Emitter<ProductsState> emit,
  ) async {
    final trimmed = rawQuery.trim();
    if (trimmed.isNotEmpty && trimmed.length < minSearchLength) {
      return;
    }

    final normalizedCurrent = state.searchQuery.trim();
    if (trimmed == normalizedCurrent &&
        (state.status == ProductsStatus.loaded ||
            state.status == ProductsStatus.empty) &&
        !state.isOffline) {
      return;
    }

    final nextState = state.copyWith(
      searchQuery: trimmed,
      isSearching: true,
      isLoadingMore: false,
    );
    final nextQuery = nextState.buildQuery(limit: pageSize, skip: 0);
    if (_inFlightSearchKey == nextQuery.cacheKey) return;

    _cancelSearchToken();
    _cancelPaginationToken();
    _inFlightSearchKey = nextQuery.cacheKey;

    emit(nextState);
    await _fetchFirstPage(
      emit,
      productQuery: nextQuery,
      preserveList: true,
    );
  }

  void _onFavoriteToggled(
    ProductFavoriteToggled event,
    Emitter<ProductsState> emit,
  ) {
    final nextFavorites = Set<int>.from(state.favoriteIds);
    if (!nextFavorites.add(event.productId)) {
      nextFavorites.remove(event.productId);
    }
    emit(
      state.copyWith(
        favoriteIds: nextFavorites,
        products: _applyFavorites(state.products, nextFavorites),
      ),
    );
  }

  void _onHighlightedChanged(
    ProductHighlightedChanged event,
    Emitter<ProductsState> emit,
  ) {
    emit(state.copyWith(highlightedProductId: event.productId));
  }

  void _onAddedToCart(
    ProductAddedToCart event,
    Emitter<ProductsState> emit,
  ) {
    emit(state.copyWith(cartCount: state.cartCount + 1));
  }

  Future<void> _onCacheCleared(
    ProductsCacheCleared event,
    Emitter<ProductsState> emit,
  ) async {
    await _repository.clearCache();
  }

  Future<List<String>> _loadCategories() async {
    final fetched = await _repository.getCategories();
    return ['all', ...fetched];
  }

  Future<void> _fetchFirstPage(
    Emitter<ProductsState> emit, {
    required ProductQuery productQuery,
    List<String>? categories,
    bool forceRefresh = false,
    bool preserveList = false,
  }) async {
    final token = CancelToken();
    _activeSearchToken = token;
    try {
      final result = await _getProducts(
        GetProductsParams(
          productQuery: productQuery,
          forceRefresh: forceRefresh,
          cancelToken: token,
        ),
      );
      if (token.isCancelled || emit.isDone) return;

      final mapped = _applyFavorites(result.products, state.favoriteIds);
      emit(
        state.copyWith(
          status: mapped.isEmpty ? ProductsStatus.empty : ProductsStatus.loaded,
          products: mapped,
          categories: categories ?? state.categories,
          total: result.total,
          hasMore: result.hasMore,
          isSearching: false,
          isLoadingMore: false,
          isOffline: result.isFromCache,
        ),
      );
    } on RequestCancelledFailure {
      // Request was cancelled by a newer search/filter; ignore silently.
    } on Failure catch (failure) {
      if (token.isCancelled || emit.isDone) return;
      emit(
        state.copyWith(
          status: preserveList && state.products.isNotEmpty
              ? ProductsStatus.loaded
              : ProductsStatus.failure,
          categories: categories ?? state.categories,
          isSearching: false,
          isLoadingMore: false,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (token.isCancelled || emit.isDone) return;
      emit(
        state.copyWith(
          status: preserveList && state.products.isNotEmpty
              ? ProductsStatus.loaded
              : ProductsStatus.failure,
          categories: categories ?? state.categories,
          isSearching: false,
          isLoadingMore: false,
          errorMessage: 'Unable to load products. Please try again.',
        ),
      );
    } finally {
      if (_activeSearchToken == token) {
        _activeSearchToken = null;
        _inFlightSearchKey = null;
      }
    }
  }

  List<Product> _applyFavorites(List<Product> items, Set<int> favorites) {
    return items
        .map((p) => p.copyWith(isFavorite: favorites.contains(p.id)))
        .toList(growable: false);
  }
}
