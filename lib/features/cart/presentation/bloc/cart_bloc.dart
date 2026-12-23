import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/cart.dart';
import '../../domain/usecases/get_carts_usecase.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// Manages user's local bag items and paginated DummyJSON `/carts`.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({required this._getCarts}) : super(const CartState()) {
    on<CartStarted>(_onStarted, transformer: droppable());
    on<CartRefreshed>(_onRefreshed, transformer: restartable());
    on<CartLoadMoreRequested>(_onLoadMore, transformer: droppable());
    on<CartProductAdded>(_onProductAdded);
    on<CartLocalQuantityChanged>(_onQuantityChanged);
  }

  static const int pageSize = 10;

  final GetCartsUseCase _getCarts;
  CancelToken? _activeToken;

  @override
  Future<void> close() {
    _cancelToken();
    return super.close();
  }

  void _cancelToken() {
    if (_activeToken != null && !_activeToken!.isCancelled) {
      _activeToken!.cancel('Cart request cancelled');
    }
    _activeToken = null;
  }

  Future<void> _onStarted(CartStarted event, Emitter<CartState> emit) async {
    if (state.status == CartStatus.loaded && state.carts.isNotEmpty) return;
    await _loadFirstPage(emit);
  }

  Future<void> _onRefreshed(
    CartRefreshed event,
    Emitter<CartState> emit,
  ) async {
    _cancelToken();
    await _loadFirstPage(emit, forceRefresh: true);
  }

  Future<void> _loadFirstPage(
    Emitter<CartState> emit, {
    bool forceRefresh = false,
  }) async {
    emit(state.copyWith(status: CartStatus.loading));
    final token = CancelToken();
    _activeToken = token;
    try {
      final page = await _getCarts(
        GetCartsParams(
          limit: pageSize,
          skip: 0,
          forceRefresh: forceRefresh,
          cancelToken: token,
        ),
      );
      if (token.isCancelled || emit.isDone) return;
      emit(
        state.copyWith(
          status: page.carts.isEmpty ? CartStatus.empty : CartStatus.loaded,
          carts: page.carts,
          total: page.total,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } on RequestCancelledFailure {
      // Ignore cancelled request.
    } on Failure catch (f) {
      if (!emit.isDone) {
        emit(
          state.copyWith(status: CartStatus.failure, errorMessage: f.message),
        );
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(
          state.copyWith(
            status: CartStatus.failure,
            errorMessage: 'Unable to load carts.',
          ),
        );
      }
    }
  }

  Future<void> _onLoadMore(
    CartLoadMoreRequested event,
    Emitter<CartState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != CartStatus.loaded) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    final token = CancelToken();
    _activeToken = token;
    try {
      final page = await _getCarts(
        GetCartsParams(
          limit: pageSize,
          skip: state.carts.length,
          cancelToken: token,
        ),
      );
      if (token.isCancelled || emit.isDone) return;
      final existing = state.carts.map((c) => c.id).toSet();
      final next = page.carts.where((c) => !existing.contains(c.id));
      final combined = [...state.carts, ...next];
      emit(
        state.copyWith(
          carts: combined,
          total: page.total,
          hasMore: combined.length < page.total && next.isNotEmpty,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (!emit.isDone) emit(state.copyWith(isLoadingMore: false));
    }
  }

  void _onProductAdded(CartProductAdded event, Emitter<CartState> emit) {
    final p = event.product;
    final items = List<CartItem>.from(state.localItems);
    final idx = items.indexWhere((item) => item.id == p.id);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      final factor = 1 - (p.discountPercentage / 100);
      items.add(
        CartItem(
          id: p.id,
          title: p.title,
          price: p.price,
          quantity: 1,
          total: p.price,
          discountPercentage: p.discountPercentage,
          discountedTotal: p.price * (factor > 0 ? factor : 1),
          thumbnail: p.thumbnail,
        ),
      );
    }
    emit(state.copyWith(localItems: items));
  }

  void _onQuantityChanged(
    CartLocalQuantityChanged event,
    Emitter<CartState> emit,
  ) {
    final items = <CartItem>[];
    for (final item in state.localItems) {
      if (item.id != event.productId) {
        items.add(item);
        continue;
      }
      final nextQty = item.quantity + event.delta;
      if (nextQty > 0) {
        items.add(item.copyWith(quantity: nextQty));
      }
    }
    emit(state.copyWith(localItems: items));
  }
}
