import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/cart.dart';

/// Monochrome card summarizing a DummyJSON cart from `/carts`.
class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({
    super.key,
    required this.cart,
    required this.onTap,
  });

  final Cart cart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbs = cart.products.take(3).toList(growable: false);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: KPadding.all16,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.03),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: KPadding.symmetric(h: AppSpacing.md, v: 5),
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius: AppRadius.chip,
                  ),
                  child: Text(
                    'Cart #${cart.id}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
                KSizedBox.w8,
                Text(
                  'User #${cart.userId}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            KSizedBox.h12,
            Row(
              children: [
                for (final item in thumbs) ...[
                  Container(
                    width: 48,
                    height: 48,
                    padding: KPadding.all4,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.circularSm,
                    ),
                    child: ProductImageView(imageUrl: item.thumbnail),
                  ),
                  KSizedBox.w8,
                ],
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${cart.totalProducts} items • ${cart.totalQuantity} qty',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    KSizedBox.h4,
                    Text(
                      cart.formattedDiscountedTotal,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
