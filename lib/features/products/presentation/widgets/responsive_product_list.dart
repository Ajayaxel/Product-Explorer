import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';
import '../bloc/products_state.dart';
import '../pages/product_overview_page.dart';
import 'offer_product_card.dart';
import 'product_card_skeleton.dart';

/// Handles loading, inline search indicator, empty, error, offline, pagination,
/// and responsive product grid/list without discarding existing results.
class ResponsiveProductList extends StatelessWidget {
  const ResponsiveProductList({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
    required this.onClearFilters,
    required this.onFavoriteTap,
    required this.onSelectProduct,
    required this.onAddToCart,
  });

  final ProductsState state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final VoidCallback onClearFilters;
  final ValueChanged<int> onFavoriteTap;
  final ValueChanged<int> onSelectProduct;
  final ValueChanged<int> onAddToCart;

  void _openOverview(BuildContext context, Product product) {
    onSelectProduct(product.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductOverviewPage(productId: product.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ProductsStatus.initial:
      case ProductsStatus.loading:
        return const ResponsiveProductSkeleton();
      case ProductsStatus.failure:
        return AppErrorView(
          message: state.errorMessage ?? 'Unable to load products.',
          onRetry: onRetry,
        );
      case ProductsStatus.empty:
        return Column(
          children: [
            if (state.isSearching) ...[
              const LinearProgressIndicator(minHeight: 2),
              KSizedBox.h12,
            ],
            AppEmptyView(
              title: 'No products found',
              subtitle: 'Try another search keyword or reset your category filter.',
              actionLabel: 'Reset filters',
              onAction: onClearFilters,
            ),
          ],
        );
      case ProductsStatus.loaded:
        return Column(
          children: [
            if (state.isSearching) ...[
              const ClipRRect(
                borderRadius: AppRadius.chip,
                child: LinearProgressIndicator(
                  minHeight: 2.5,
                  color: AppColors.black,
                  backgroundColor: AppColors.surface,
                ),
              ),
              KSizedBox.h12,
            ],
            if (state.errorMessage != null) ...[
              _InlineErrorStrip(message: state.errorMessage!, onRetry: onRetry),
              KSizedBox.h12,
            ],
            if (state.isOffline) ...[
              OfflineBanner(onRetry: onRetry),
              KSizedBox.h12,
            ],
            _ResponsiveGrid(
              products: state.products,
              highlightedId: state.activeHighlightedId,
              onCardTap: (p) => _openOverview(context, p),
              onFavoriteTap: onFavoriteTap,
              onAddToCart: onAddToCart,
            ),
            if (state.isLoadingMore) ...[
              KSizedBox.h12,
              const ProductCardSkeleton(),
            ] else if (state.hasMore && !state.isOffline) ...[
              KSizedBox.h16,
              OutlinedButton(
                onPressed: onLoadMore,
                child: Text(
                  'Load More (${state.products.length}/${state.total})',
                ),
              ),
            ],
          ],
        );
    }
  }
}

class _InlineErrorStrip extends StatelessWidget {
  const _InlineErrorStrip({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.symmetric(h: AppSpacing.md, v: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circularMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.priceHighlight,
          ),
          KSizedBox.w8,
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
            ),
          ),
          GestureDetector(
            onTap: onRetry,
            child: const Text(
              'Retry',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.products,
    required this.highlightedId,
    required this.onCardTap,
    required this.onFavoriteTap,
    required this.onAddToCart,
  });

  final List<Product> products;
  final int highlightedId;
  final ValueChanged<Product> onCardTap;
  final ValueChanged<int> onFavoriteTap;
  final ValueChanged<int> onAddToCart;

  @override
  Widget build(BuildContext context) {
    final columns = AppResponsive.productGridColumns(context);
    if (columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < products.length; i++) ...[
            OfferProductCard(
              product: products[i],
              isHighlighted: products[i].id == highlightedId,
              onCardTap: () => onCardTap(products[i]),
              onFavoriteTap: () => onFavoriteTap(products[i].id),
              onShopNowTap: () => onCardTap(products[i]),
              onQuickBagTap: () => onAddToCart(products[i].id),
            ),
            if (i < products.length - 1) KSizedBox.h12,
          ],
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 186,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return OfferProductCard(
          product: product,
          isHighlighted: product.id == highlightedId,
          onCardTap: () => onCardTap(product),
          onFavoriteTap: () => onFavoriteTap(product.id),
          onShopNowTap: () => onCardTap(product),
          onQuickBagTap: () => onAddToCart(product.id),
        );
      },
    );
  }
}
