import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';

/// Events processed by [CartBloc].
sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => const [];
}

final class CartStarted extends CartEvent {
  const CartStarted();
}

final class CartRefreshed extends CartEvent {
  const CartRefreshed();
}

final class CartLoadMoreRequested extends CartEvent {
  const CartLoadMoreRequested();
}

final class CartProductAdded extends CartEvent {
  const CartProductAdded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

final class CartLocalQuantityChanged extends CartEvent {
  const CartLocalQuantityChanged({
    required this.productId,
    required this.delta,
  });

  final int productId;
  final int delta;

  @override
  List<Object?> get props => [productId, delta];
}
