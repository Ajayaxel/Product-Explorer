import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/cart.dart';
import '../../domain/usecases/get_carts_usecase.dart';

sealed class CartDetailEvent extends Equatable {
  const CartDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class CartDetailRequested extends CartDetailEvent {
  const CartDetailRequested(this.cartId);

  final int cartId;

  @override
  List<Object?> get props => [cartId];
}

enum CartDetailStatus { initial, loading, loaded, failure }

final class CartDetailState extends Equatable {
  const CartDetailState({
    this.status = CartDetailStatus.initial,
    this.cart,
    this.errorMessage,
  });

  final CartDetailStatus status;
  final Cart? cart;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, cart, errorMessage];
}

/// Fetches a single DummyJSON cart from `/carts/{id}`.
class CartDetailBloc extends Bloc<CartDetailEvent, CartDetailState> {
  CartDetailBloc({required this._getCartById})
      : super(const CartDetailState()) {
    on<CartDetailRequested>(_onRequested);
  }

  final GetCartByIdUseCase _getCartById;

  Future<void> _onRequested(
    CartDetailRequested event,
    Emitter<CartDetailState> emit,
  ) async {
    emit(const CartDetailState(status: CartDetailStatus.loading));
    try {
      final cart = await _getCartById(event.cartId);
      emit(CartDetailState(status: CartDetailStatus.loaded, cart: cart));
    } on Failure catch (f) {
      emit(
        CartDetailState(
          status: CartDetailStatus.failure,
          errorMessage: f.message,
        ),
      );
    } catch (_) {
      emit(
        const CartDetailState(
          status: CartDetailStatus.failure,
          errorMessage: 'Unable to load cart details.',
        ),
      );
    }
  }
}
