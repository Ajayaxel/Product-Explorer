import 'package:equatable/equatable.dart';

import '../../domain/entities/product_query.dart';

/// Events processed by [ProductsBloc].
sealed class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => const [];
}

final class ProductsStarted extends ProductsEvent {
  const ProductsStarted();
}

final class ProductsRefreshed extends ProductsEvent {
  const ProductsRefreshed();
}

final class ProductsLoadMoreRequested extends ProductsEvent {
  const ProductsLoadMoreRequested();
}

final class ProductsCategoryChanged extends ProductsEvent {
  const ProductsCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

final class ProductsSearchChanged extends ProductsEvent {
  const ProductsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ProductsSearchSubmitted extends ProductsEvent {
  const ProductsSearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ProductsSearchCleared extends ProductsEvent {
  const ProductsSearchCleared();
}

final class ProductsFilterChanged extends ProductsEvent {
  const ProductsFilterChanged({
    this.sortBy,
    this.order,
    this.modifiedAfter,
    this.modifiedBefore,
  });

  final String? sortBy;
  final ProductSortOrder? order;
  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;

  @override
  List<Object?> get props => [sortBy, order, modifiedAfter, modifiedBefore];
}

final class ProductFavoriteToggled extends ProductsEvent {
  const ProductFavoriteToggled(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

final class ProductHighlightedChanged extends ProductsEvent {
  const ProductHighlightedChanged(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

final class ProductAddedToCart extends ProductsEvent {
  const ProductAddedToCart(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

final class ProductsCacheCleared extends ProductsEvent {
  const ProductsCacheCleared();
}
