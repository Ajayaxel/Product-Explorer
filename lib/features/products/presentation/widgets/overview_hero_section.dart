import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';

/// Modern studio-style product gallery header with floating circular controls,
/// rounded pedestal backdrop, page counter badge, and thumbnail selector.
class OverviewHeroSection extends StatefulWidget {
  const OverviewHeroSection({
    super.key,
    required this.product,
    required this.onBack,
    required this.onInfo,
  });

  final Product product;
  final VoidCallback onBack;
  final VoidCallback onInfo;

  @override
  State<OverviewHeroSection> createState() => _OverviewHeroSectionState();
}

class _OverviewHeroSectionState extends State<OverviewHeroSection> {
  late final PageController _pageController;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant OverviewHeroSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _activeIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: AppConstants.defaultAnimationDuration,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.galleryImages;
    final safeIndex =
        images.isEmpty ? 0 : _activeIndex.clamp(0, images.length - 1);
    final isWide = !AppResponsive.isMobile(context);

    return Container(
      margin: isWide
          ? KPadding.all16
          : KPadding.symmetric(h: AppSpacing.lg, v: AppSpacing.xs),
      padding: KPadding.symmetric(h: AppSpacing.lg, v: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7F7F8), Color(0xFFF1F1F3)],
        ),
        borderRadius: isWide
            ? AppRadius.circularXl
            : const BorderRadius.all(Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _FloatingCircleBtn(
                icon: Icons.arrow_back_rounded,
                onTap: widget.onBack,
              ),
              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimary,
                ),
              ),
              _FloatingCircleBtn(
                icon: Icons.info_outline_rounded,
                onTap: widget.onInfo,
              ),
            ],
          ),
          KSizedBox.h12,
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 220,
                child: images.isEmpty
                    ? const ProductImageView(imageUrl: '')
                    : PageView.builder(
                        controller: _pageController,
                        itemCount: images.length,
                        onPageChanged: (index) =>
                            setState(() => _activeIndex = index),
                        itemBuilder: (_, index) => Padding(
                          padding: KPadding.h16,
                          child: ProductImageView(imageUrl: images[index]),
                        ),
                      ),
              ),
              if (images.length > 1)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: KPadding.symmetric(h: AppSpacing.sm, v: 4),
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      '${safeIndex + 1} / ${images.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (images.length > 1) ...[
            KSizedBox.h12,
            SizedBox(
              height: 54,
              child: ListView.separated(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, _) => KSizedBox.w8,
                itemBuilder: (_, index) {
                  final isSelected = index == safeIndex;
                  return GestureDetector(
                    onTap: () => _goToPage(index),
                    child: AnimatedContainer(
                      duration: AppConstants.defaultAnimationDuration,
                      width: 54,
                      padding: KPadding.all4,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: AppRadius.circularMd,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.black
                              : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: ProductImageView(imageUrl: images[index]),
                    ),
                  );
                },
              ),
            ),
          ],
          KSizedBox.h8,
        ],
      ),
    );
  }
}

class _FloatingCircleBtn extends StatelessWidget {
  const _FloatingCircleBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleIconButton(
        icon: icon,
        backgroundColor: AppColors.white,
        onTap: onTap,
      ),
    );
  }
}
