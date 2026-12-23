import 'package:flutter/widgets.dart';

import '../constants/app_spacing.dart';

/// Reusable constant [EdgeInsets] presets built on [AppSpacing].
///
/// Use directly with `Padding`, `Container`, `ListView`, `SliverPadding`, etc.:
/// ```dart
/// Padding(
///   padding: KPadding.screen,
///   child: ...
/// )
/// ```
abstract final class KPadding {
  static const EdgeInsets zero = EdgeInsets.zero;

  // All-sides presets
  static const EdgeInsets all2 = EdgeInsets.all(AppSpacing.xxs);
  static const EdgeInsets all4 = EdgeInsets.all(AppSpacing.xs);
  static const EdgeInsets all8 = EdgeInsets.all(AppSpacing.sm);
  static const EdgeInsets all12 = EdgeInsets.all(AppSpacing.md);
  static const EdgeInsets all16 = EdgeInsets.all(AppSpacing.lg);
  static const EdgeInsets all20 = EdgeInsets.all(AppSpacing.xl);
  static const EdgeInsets all24 = EdgeInsets.all(AppSpacing.xxl);
  static const EdgeInsets all32 = EdgeInsets.all(AppSpacing.xxxl);

  // Horizontal symmetric presets
  static const EdgeInsets h4 = EdgeInsets.symmetric(horizontal: AppSpacing.xs);
  static const EdgeInsets h8 = EdgeInsets.symmetric(horizontal: AppSpacing.sm);
  static const EdgeInsets h12 = EdgeInsets.symmetric(horizontal: AppSpacing.md);
  static const EdgeInsets h16 = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
  static const EdgeInsets h20 = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
  static const EdgeInsets h24 = EdgeInsets.symmetric(horizontal: AppSpacing.xxl);
  static const EdgeInsets h32 = EdgeInsets.symmetric(horizontal: AppSpacing.xxxl);

  // Vertical symmetric presets
  static const EdgeInsets v4 = EdgeInsets.symmetric(vertical: AppSpacing.xs);
  static const EdgeInsets v8 = EdgeInsets.symmetric(vertical: AppSpacing.sm);
  static const EdgeInsets v12 = EdgeInsets.symmetric(vertical: AppSpacing.md);
  static const EdgeInsets v16 = EdgeInsets.symmetric(vertical: AppSpacing.lg);
  static const EdgeInsets v20 = EdgeInsets.symmetric(vertical: AppSpacing.xl);
  static const EdgeInsets v24 = EdgeInsets.symmetric(vertical: AppSpacing.xxl);
  static const EdgeInsets v32 = EdgeInsets.symmetric(vertical: AppSpacing.xxxl);

  // Common directional presets
  static const EdgeInsets bottom8 = EdgeInsets.only(bottom: AppSpacing.sm);
  static const EdgeInsets bottom12 = EdgeInsets.only(bottom: AppSpacing.md);
  static const EdgeInsets bottom16 = EdgeInsets.only(bottom: AppSpacing.lg);
  static const EdgeInsets bottom24 = EdgeInsets.only(bottom: AppSpacing.xxl);
  static const EdgeInsets top8 = EdgeInsets.only(top: AppSpacing.sm);
  static const EdgeInsets top16 = EdgeInsets.only(top: AppSpacing.lg);

  // Semantic presets
  static const EdgeInsets screen = EdgeInsets.symmetric(
    horizontal: AppSpacing.screenHorizontal,
    vertical: AppSpacing.screenVertical,
  );
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: AppSpacing.screenHorizontal,
  );
  static const EdgeInsets card = EdgeInsets.all(AppSpacing.cardPadding);
  static const EdgeInsets listTile = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets button = EdgeInsets.symmetric(
    horizontal: AppSpacing.xl,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets input = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
  static const EdgeInsets chip = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.xs,
  );
  static const EdgeInsets dialog = EdgeInsets.all(AppSpacing.xxl);

  // Dynamic builders when a preset does not fit
  static EdgeInsets all(double value) => EdgeInsets.all(value);

  static EdgeInsets symmetric({double h = 0, double v = 0}) =>
      EdgeInsets.symmetric(horizontal: h, vertical: v);

  static EdgeInsets only({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);
}

/// Reusable padding widget wrapping [Padding] with clean named presets.
class KPad extends StatelessWidget {
  const KPad({
    super.key,
    required this.padding,
    required this.child,
  });

  const KPad.screen({super.key, required this.child})
      : padding = KPadding.screen;

  const KPad.card({super.key, required this.child}) : padding = KPadding.card;

  const KPad.horizontal({super.key, required this.child})
      : padding = KPadding.screenHorizontal;

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: padding, child: child);
  }
}
