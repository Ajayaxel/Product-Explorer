import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/cart.dart';
import '../bloc/cart_detail_bloc.dart';

/// Body for [CartDetailPage] rendering live `/carts/{id}` summary & items.
class CartDetailBody extends StatelessWidget {
  const CartDetailBody({super.key, required this.cartId});

  final int cartId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartDetailBloc, CartDetailState>(
      builder: (context, state) {
        switch (state.status) {
          case CartDetailStatus.initial:
          case CartDetailStatus.loading:
            return const AppLoadingIndicator(label: 'Loading cart details...');
          case CartDetailStatus.failure:
            return Padding(
              padding: KPadding.all20,
              child: Center(
                child: AppErrorView(
                  message: state.errorMessage ?? 'Unable to load cart.',
                  onRetry: () => context
                      .read<CartDetailBloc>()
                      .add(CartDetailRequested(cartId)),
                ),
              ),
            );
          case CartDetailStatus.loaded:
            final cart = state.cart!;
            return ResponsiveContainer(
              child: ListView(
                padding: KPadding.screen,
                children: [
                  _CartSummaryBanner(cart: cart),
                  KSizedBox.h20,
                  SectionHeader(
                    title: 'Cart Items',
                    subtitle:
                        '${cart.totalProducts} products • ${cart.totalQuantity} total units',
                  ),
                  KSizedBox.h12,
                  ...cart.products.map((item) => _CartItemTile(item: item)),
                ],
              ),
            );
        }
      },
    );
  }
}

class _CartSummaryBanner extends StatelessWidget {
  const _CartSummaryBanner({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.all20,
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: AppRadius.circularXl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cart #${cart.id} • User #${cart.userId}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.white.withValues(alpha: 0.72),
                  ),
                ),
                KSizedBox.h4,
                Text(
                  cart.formattedDiscountedTotal,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
                KSizedBox.h4,
                Text(
                  'Original ${cart.formattedTotal} • Saved ${cart.formattedSavings}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: KPadding.all12,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_cart_checkout_rounded,
              color: AppColors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: KPadding.bottom12,
      child: Container(
        padding: KPadding.all12,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              padding: KPadding.all4,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.circularSm,
              ),
              child: ProductImageView(imageUrl: item.thumbnail),
            ),
            KSizedBox.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  KSizedBox.h4,
                  Text(
                    '${item.formattedPrice} × ${item.quantity}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            KSizedBox.w8,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.formattedDiscountedTotal,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.priceHighlight,
                  ),
                ),
                KSizedBox.h2,
                Text(
                  '-${item.discountPercentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
