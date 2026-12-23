import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';

/// Modern monochrome Product Details body: brand/stock pills, title, pricing,
/// rating badge, description, delivery/warranty bento tiles, specs, and reviews.
class OverviewDetailsSection extends StatelessWidget {
  const OverviewDetailsSection({
    super.key,
    required this.product,
    required this.onFavoriteTap,
  });

  final Product product;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TopMetaRow(product: product, onFavoriteTap: onFavoriteTap),
        KSizedBox.h12,
        Text(
          product.title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.2,
            color: AppColors.textPrimary,
          ),
        ),
        KSizedBox.h12,
        _PriceAndRatingRow(product: product),
        KSizedBox.h16,
        const Divider(height: 1, color: AppColors.border),
        KSizedBox.h16,
        Text(
          product.description,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        KSizedBox.h20,
        _HighlightsRow(product: product),
        KSizedBox.h16,
        _SpecsCard(product: product),
        if (product.tags.isNotEmpty) ...[
          KSizedBox.h16,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: product.tags.map((t) => _TagChip(tag: t)).toList(),
          ),
        ],
        if (product.reviews.isNotEmpty) ...[
          KSizedBox.h24,
          Row(
            children: [
              const Text(
                'Customer Reviews',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              KSizedBox.w8,
              Container(
                padding: KPadding.symmetric(h: AppSpacing.sm, v: 2),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.chip,
                ),
                child: Text(
                  '${product.reviews.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          KSizedBox.h12,
          ...product.reviews.map((review) => _ReviewCard(review: review)),
        ],
      ],
    );
  }
}

class _TopMetaRow extends StatelessWidget {
  const _TopMetaRow({
    required this.product,
    required this.onFavoriteTap,
  });

  final Product product;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _PillBadge(label: product.brand, filled: true),
              _PillBadge(label: product.formattedCategory),
              _PillBadge(
                label: '${product.availabilityStatus} (${product.stock})',
              ),
            ],
          ),
        ),
        KSizedBox.w8,
        CircleIconButton(
          size: 38,
          iconSize: 18,
          icon: product.isFavorite ? Icons.favorite : Icons.favorite_border,
          iconColor:
              product.isFavorite ? AppColors.black : AppColors.textSecondary,
          onTap: onFavoriteTap,
        ),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.symmetric(h: AppSpacing.md, v: 5),
      decoration: BoxDecoration(
        color: filled ? AppColors.black : AppColors.surface,
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: filled ? AppColors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PriceAndRatingRow extends StatelessWidget {
  const _PriceAndRatingRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.priceHighlight,
                ),
              ),
              if (product.discountPercentage > 0) ...[
                Text(
                  product.formattedOriginalPrice,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textTertiary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Container(
                  padding: KPadding.symmetric(h: AppSpacing.sm, v: 3),
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius: AppRadius.chip,
                  ),
                  child: Text(
                    '-${product.discountPercentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        KSizedBox.w8,
        Container(
          padding: KPadding.symmetric(h: AppSpacing.md, v: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.chip,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.ratingStar, size: 16),
              KSizedBox.w4,
              Text(
                product.rating.toStringAsFixed(2),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightsRow extends StatelessWidget {
  const _HighlightsRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final shipping = product.shippingInformation.isNotEmpty
        ? product.shippingInformation
        : 'Standard delivery';
    final warranty = product.warrantyInformation.isNotEmpty
        ? product.warrantyInformation
        : 'Standard warranty';

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 280) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BentoTile(
                icon: Icons.local_shipping_outlined,
                title: 'Shipping',
                value: shipping,
              ),
              KSizedBox.h12,
              _BentoTile(
                icon: Icons.verified_user_outlined,
                title: 'Warranty',
                value: warranty,
              ),
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _BentoTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'Shipping',
                  value: shipping,
                ),
              ),
              KSizedBox.w12,
              Expanded(
                child: _BentoTile(
                  icon: Icons.verified_user_outlined,
                  title: 'Warranty',
                  value: warranty,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.all12,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.black),
          KSizedBox.h8,
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          KSizedBox.h2,
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecsCard extends StatelessWidget {
  const _SpecsCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      if (product.sku.isNotEmpty) ('SKU', product.sku),
      if (product.weight > 0) ('Weight', '${product.weight} g'),
      if (product.dimensions != null)
        ('Dimensions', product.dimensions!.formatted),
      if (product.barcode.isNotEmpty) ('Barcode', product.barcode),
      if (product.returnPolicy.isNotEmpty) ('Returns', product.returnPolicy),
      ('Min. Order', '${product.minimumOrderQuantity} units'),
    ];

    return Container(
      padding: KPadding.card,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Specifications',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          KSizedBox.h12,
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              children: [
                Text(
                  rows[i].$1,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                KSizedBox.w12,
                Expanded(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1) ...[
              KSizedBox.h8,
              const Divider(height: 1, color: AppColors.border),
              KSizedBox.h8,
            ],
          ],
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.chip,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.chip,
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '#$tag',
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ProductReview review;

  @override
  Widget build(BuildContext context) {
    final initial = review.reviewerName.isNotEmpty
        ? review.reviewerName[0].toUpperCase()
        : '?';
    final dateText = review.date.length >= 10
        ? review.date.substring(0, 10)
        : review.date;

    return Padding(
      padding: KPadding.bottom8,
      child: Container(
        padding: KPadding.all16,
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: AppRadius.circularLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.black,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
                KSizedBox.w8,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.reviewerName,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (dateText.isNotEmpty)
                        Text(
                          dateText,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    5,
                    (i) => Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: i < review.rating
                          ? AppColors.ratingStar
                          : AppColors.border,
                    ),
                  ),
                ),
              ],
            ),
            KSizedBox.h8,
            Text(
              review.comment,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
