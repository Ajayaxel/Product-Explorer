import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Skeleton card mirroring [OfferProductCard] geometry during API loading.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.all16,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: AppShimmer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(
                  width: 72,
                  height: 72,
                  borderRadius: AppRadius.circularMd,
                ),
                KSizedBox.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShimmerBox(width: 140, height: 15),
                      KSizedBox.h8,
                      const ShimmerBox(width: 96, height: 12),
                      KSizedBox.h12,
                      const ShimmerBox(width: 68, height: 15),
                    ],
                  ),
                ),
                KSizedBox.w8,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const ShimmerBox(width: 32, height: 32, isCircle: true),
                    KSizedBox.h20,
                    const ShimmerBox(width: 30, height: 11),
                  ],
                ),
              ],
            ),
            KSizedBox.h12,
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShimmerBox(width: 64, height: 11),
                      KSizedBox.h4,
                      const ShimmerBox(width: 72, height: 15),
                    ],
                  ),
                ),
                ShimmerBox(
                  width: 94,
                  height: 38,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                KSizedBox.w8,
                const ShimmerBox(width: 38, height: 38, isCircle: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive skeleton list/grid shown while fetching API products.
class ResponsiveProductSkeleton extends StatelessWidget {
  const ResponsiveProductSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final columns = AppResponsive.productGridColumns(context);
    if (columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            const ProductCardSkeleton(),
            if (i < itemCount - 1) KSizedBox.h12,
          ],
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: columns * 2,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 186,
      ),
      itemBuilder: (_, _) => const ProductCardSkeleton(),
    );
  }
}
