import 'package:equatable/equatable.dart';

/// Events processed by [ProductDetailBloc].
sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => const [];
}

/// Fetches full product details for [productId] from `/products/{id}`.
final class ProductDetailRequested extends ProductDetailEvent {
  const ProductDetailRequested(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}
