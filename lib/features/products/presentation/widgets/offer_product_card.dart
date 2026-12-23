import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';

/// Monochrome product card displaying image, title, category, rating, and price.
class OfferProductCard extends StatelessWidget {
  const OfferProductCard({
    super.key,
    required this.product,
    required this.isHighlighted,
    required this.onCardTap,
    required this.onFavoriteTap,
    required this.onShopNowTap,
    required this.onQuickBagTap,
  });

  final Product product;
  final bool isHighlighted;
  final VoidCallback onCardTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback onShopNowTap;
  final VoidCallback onQuickBagTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCardTap,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            _ProductTopRow(product: product, onFavoriteTap: onFavoriteTap),
            KSizedBox.h12,
            _ProductBottomRow(
              product: product,
              isHighlighted: isHighlighted,
              onShopNowTap: onShopNowTap,
              onQuickBagTap: onQuickBagTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductTopRow extends StatelessWidget {
  const _ProductTopRow({
    required this.product,
    required this.onFavoriteTap,
  });

  final Product product;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 72,
          height: 72,
          padding: KPadding.all8,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.circularMd,
          ),
          child: ProductImageView(imageUrl: product.thumbnail),
        ),
        KSizedBox.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              KSizedBox.h4,
              Row(
                children: [
                  Flexible(
                    child: Text(
                      product.formattedCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  KSizedBox.w8,
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: AppColors.ratingStar,
                  ),
                  KSizedBox.w2,
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              KSizedBox.h8,
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        KSizedBox.w8,
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CircleIconButton(
              size: 32,
              iconSize: 16,
              icon: Icons.favorite,
              iconColor: product.isFavorite
                  ? AppColors.black
                  : AppColors.textTertiary.withValues(alpha: 0.45),
              onTap: onFavoriteTap,
            ),
            KSizedBox.h16,
            Text(
              '-${product.discountPercentage.round()}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.priceHighlight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProductBottomRow extends StatelessWidget {
  const _ProductBottomRow({
    required this.product,
    required this.isHighlighted,
    required this.onShopNowTap,
    required this.onQuickBagTap,
  });

  final Product product;
  final bool isHighlighted;
  final VoidCallback onShopNowTap;
  final VoidCallback onQuickBagTap;

  @override
  Widget build(BuildContext context) {
    final ctaBg = isHighlighted ? AppColors.black : AppColors.surface;
    final ctaFg = isHighlighted ? AppColors.white : AppColors.textSecondary;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              KSizedBox.h2,
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onShopNowTap,
          child: Container(
            height: 38,
            padding: KPadding.h20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ctaBg,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              'Shop Now',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ctaFg,
              ),
            ),
          ),
        ),
        KSizedBox.w8,
        CircleIconButton(
          size: 38,
          iconSize: 18,
          icon: Icons.shopping_bag_outlined,
          backgroundColor: ctaBg,
          iconColor: ctaFg,
          onTap: onQuickBagTap,
        ),
      ],
    );
  }
}
