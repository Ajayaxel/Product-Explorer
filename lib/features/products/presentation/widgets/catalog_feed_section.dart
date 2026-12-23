import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../cart/cart.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';
import '../bloc/products_state.dart';
import 'responsive_product_list.dart';

/// Reusable search-aware section header + paginated product feed.
class CatalogFeedSection extends StatelessWidget {
  const CatalogFeedSection({
    super.key,
    required this.state,
    this.onViewAllTap,
  });

  final ProductsState state;
  final VoidCallback? onViewAllTap;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    final isSearching = state.searchQuery.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: isSearching ? 'Search Results' : 'Special Offers',
          subtitle: isSearching
              ? '${state.total} found for "${state.searchQuery}"'
              : "Don't miss out on our exclusive deals.",
          actionLabel: isSearching ? 'Clear' : 'View All',
          onActionTap: () {
            if (isSearching) {
              bloc.add(const ProductsSearchCleared());
            } else if (onViewAllTap != null) {
              onViewAllTap!();
            } else {
              bloc.add(const ProductsCategoryChanged('all'));
            }
          },
        ),
        KSizedBox.h12,
        ResponsiveProductList(
          state: state,
          onRetry: () => bloc.add(const ProductsRefreshed()),
          onLoadMore: () => bloc.add(const ProductsLoadMoreRequested()),
          onClearFilters: () => bloc.add(const ProductsCategoryChanged('all')),
          onFavoriteTap: (id) => bloc.add(ProductFavoriteToggled(id)),
          onSelectProduct: (id) => bloc.add(ProductHighlightedChanged(id)),
          onAddToCart: (id) {
            bloc.add(ProductAddedToCart(id));
            final product = state.byId(id);
            if (product != null) {
              context.read<CartBloc>().add(CartProductAdded(product));
            }
            AppToast.showTopRight(
              context,
              title: 'Added to Cart',
              subtitle: product?.title,
            );
          },
        ),
      ],
    );
  }
}
