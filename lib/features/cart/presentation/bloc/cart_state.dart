import 'package:equatable/equatable.dart';

import '../../domain/entities/cart.dart';

enum CartStatus { initial, loading, loaded, empty, failure }

/// Immutable state emitted by [CartBloc].
final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.localItems = const [],
    this.carts = const [],
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final CartStatus status;
  final List<CartItem> localItems;
  final List<Cart> carts;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;

  int get localItemCount =>
      localItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get localSubtotal =>
      localItems.fold<double>(0, (sum, item) => sum + item.discountedTotal);

  String get formattedLocalSubtotal => '\$${localSubtotal.toStringAsFixed(2)}';

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? localItems,
    List<Cart>? carts,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      localItems: localItems ?? this.localItems,
      carts: carts ?? this.carts,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        localItems,
        carts,
        total,
        hasMore,
        isLoadingMore,
        errorMessage,
      ];
}
