import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Shimmer skeleton displayed when loading product details directly.
class OverviewSkeleton extends StatelessWidget {
  const OverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 290,
            color: AppColors.surface,
          ),
          Padding(
            padding: KPadding.all20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 110, height: 14),
                KSizedBox.h12,
                const ShimmerBox(width: 240, height: 22),
                KSizedBox.h12,
                const ShimmerBox(width: 140, height: 20),
                KSizedBox.h16,
                const ShimmerBox(height: 14),
                KSizedBox.h8,
                const ShimmerBox(height: 14),
                KSizedBox.h8,
                const ShimmerBox(width: 210, height: 14),
                KSizedBox.h20,
                const ShimmerBox(
                  height: 120,
                  borderRadius: AppRadius.circularLg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
