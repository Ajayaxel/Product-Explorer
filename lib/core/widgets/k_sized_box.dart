import 'package:flutter/widgets.dart';

import '../constants/app_spacing.dart';

/// Reusable constant [SizedBox] spacers built on [AppSpacing].
///
/// Prefer the compile-time `const` fields (e.g. `KSizedBox.h16`, `KSizedBox.w8`)
/// inside `Column`, `Row`, and `ListView` to avoid unnecessary allocations.
abstract final class KSizedBox {
  // Empty / structural boxes
  static const SizedBox shrink = SizedBox.shrink();
  static const SizedBox expand = SizedBox.expand();

  // Vertical gaps (height)
  static const SizedBox h2 = SizedBox(height: AppSpacing.xxs);
  static const SizedBox h4 = SizedBox(height: AppSpacing.xs);
  static const SizedBox h8 = SizedBox(height: AppSpacing.sm);
  static const SizedBox h12 = SizedBox(height: AppSpacing.md);
  static const SizedBox h16 = SizedBox(height: AppSpacing.lg);
  static const SizedBox h20 = SizedBox(height: AppSpacing.xl);
  static const SizedBox h24 = SizedBox(height: AppSpacing.xxl);
  static const SizedBox h32 = SizedBox(height: AppSpacing.xxxl);
  static const SizedBox h40 = SizedBox(height: AppSpacing.huge);
  static const SizedBox h48 = SizedBox(height: AppSpacing.massive);
  static const SizedBox h64 = SizedBox(height: AppSpacing.section);

  // Horizontal gaps (width)
  static const SizedBox w2 = SizedBox(width: AppSpacing.xxs);
  static const SizedBox w4 = SizedBox(width: AppSpacing.xs);
  static const SizedBox w8 = SizedBox(width: AppSpacing.sm);
  static const SizedBox w12 = SizedBox(width: AppSpacing.md);
  static const SizedBox w16 = SizedBox(width: AppSpacing.lg);
  static const SizedBox w20 = SizedBox(width: AppSpacing.xl);
  static const SizedBox w24 = SizedBox(width: AppSpacing.xxl);
  static const SizedBox w32 = SizedBox(width: AppSpacing.xxxl);
  static const SizedBox w40 = SizedBox(width: AppSpacing.huge);
  static const SizedBox w48 = SizedBox(width: AppSpacing.massive);
  static const SizedBox w64 = SizedBox(width: AppSpacing.section);

  // Semantic gaps
  static const SizedBox inlineGap = w8;
  static const SizedBox itemGap = h12;
  static const SizedBox sectionGap = h24;

  // Dynamic helpers for non-standard dimensions
  static SizedBox h(double height) => SizedBox(height: height);
  static SizedBox w(double width) => SizedBox(width: width);
  static SizedBox square(double dimension) =>
      SizedBox.square(dimension: dimension);
  static SizedBox size({double? width, double? height}) =>
      SizedBox(width: width, height: height);
}
