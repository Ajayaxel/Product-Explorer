import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../cart/cart.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_detail_bloc.dart';
import '../bloc/product_detail_event.dart';
import '../bloc/product_detail_state.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';
import 'overview_bottom_bar.dart';
import 'overview_details_section.dart';
import 'overview_hero_section.dart';
import 'overview_skeleton.dart';

/// Reusable body for [ProductOverviewPage] handling loading, error, and responsive layout.
class OverviewBody extends StatelessWidget {
  const OverviewBody({super.key, required this.productId});

  final int productId;

  void _addToCart(BuildContext context, Product product, {bool isBuyNow = false}) {
    context.read<ProductsBloc>().add(ProductAddedToCart(product.id));
    context.read<CartBloc>().add(CartProductAdded(product));
    AppToast.showTopRight(
      context,
      title: isBuyNow ? 'Order Ready' : 'Added to Cart',
      subtitle: product.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !AppResponsive.isMobile(context);
    final favoriteIds = context.select<ProductsBloc, Set<int>>(
      (b) => b.state.favoriteIds,
    );

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, detailState) {
        if (detailState.status == ProductDetailStatus.loading &&
            detailState.product == null) {
          return const Scaffold(body: SafeArea(child: OverviewSkeleton()));
        }
        if (detailState.status == ProductDetailStatus.failure &&
            detailState.product == null) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: KPadding.all20,
                child: Center(
                  child: AppErrorView(
                    message: detailState.errorMessage ??
                        'Unable to load product details.',
                    onRetry: () => context
                        .read<ProductDetailBloc>()
                        .add(ProductDetailRequested(productId)),
                  ),
                ),
              ),
            ),
          );
        }

        final product = detailState.product!
            .copyWith(isFavorite: favoriteIds.contains(productId));
        final hero = OverviewHeroSection(
          product: product,
          onBack: () => Navigator.of(context).pop(),
          onInfo: () => AppToast.showTopRight(
            context,
            title: product.brand,
            subtitle: 'SKU: ${product.sku.isEmpty ? product.id : product.sku}',
            icon: Icons.info_outline_rounded,
          ),
        );
        final details = Padding(
          padding: KPadding.all20,
          child: OverviewDetailsSection(
            product: product,
            onFavoriteTap: () => context
                .read<ProductsBloc>()
                .add(ProductFavoriteToggled(product.id)),
          ),
        );

        return Scaffold(
          backgroundColor: AppColors.white,
          bottomNavigationBar: ResponsiveContainer(
            child: OverviewBottomBar(
              onAddToCart: () => _addToCart(context, product),
              onBuyNow: () => _addToCart(context, product, isBuyNow: true),
            ),
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: hero),
                        Expanded(child: SingleChildScrollView(child: details)),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(children: [hero, details]),
                    ),
            ),
          ),
        );
      },
    );
  }
}
