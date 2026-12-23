import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Elevated monochrome bottom action bar with smooth spring bounce & check morph
/// animation when "Add to cart" is tapped.
class OverviewBottomBar extends StatefulWidget {
  const OverviewBottomBar({
    super.key,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  State<OverviewBottomBar> createState() => _OverviewBottomBarState();
}

class _OverviewBottomBarState extends State<OverviewBottomBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _scale;
  Timer? _resetTimer;
  bool _recentlyAdded = false;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.93), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.93, end: 1.04), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _bounceController.dispose();
    super.dispose();
  }

  void _handleAddTap() {
    widget.onAddToCart();
    _bounceController.forward(from: 0);
    setState(() => _recentlyAdded = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) setState(() => _recentlyAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: KPadding.symmetric(h: AppSpacing.lg, v: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ScaleTransition(
                scale: _scale,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _recentlyAdded ? AppColors.black : AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: _recentlyAdded
                          ? AppColors.black
                          : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    onTap: _handleAddTap,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: _recentlyAdded
                          ? const Row(
                              key: ValueKey('added'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: AppColors.white,
                                ),
                                KSizedBox.w8,
                                Text(
                                  'Added!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            )
                          : const Row(
                              key: ValueKey('add'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 18,
                                  color: AppColors.black,
                                ),
                                KSizedBox.w8,
                                Text(
                                  'Add to cart',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
            KSizedBox.w12,
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: widget.onBuyNow,
                  child: const Text(
                    'Buy Now',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
