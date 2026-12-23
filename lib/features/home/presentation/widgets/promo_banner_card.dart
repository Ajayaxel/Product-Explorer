import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Hero promotional banner card with monochrome copy, black CTA pill, and visual.
class PromoBannerCard extends StatelessWidget {
  const PromoBannerCard({
    super.key,
    required this.onShopNowTap,
  });

  final VoidCallback onShopNowTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppAssets.promoBanner,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.surface,
                    AppColors.surface.withValues(alpha: 0.88),
                    AppColors.surface.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.42, 0.64],
                ),
              ),
            ),
          ),
          Padding(
            padding: KPadding.all20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Get 30% off on\nSwimwear!',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: AppColors.textPrimary,
                  ),
                ),
                KSizedBox.h4,
                const Text(
                  'Limited time offer. Shop now!',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                KSizedBox.h12,
                GestureDetector(
                  onTap: onShopNowTap,
                  child: Container(
                    padding: KPadding.symmetric(h: AppSpacing.lg, v: 9),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: const Text(
                      'Shop Now',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
