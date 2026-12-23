/// Design-system spacing tokens based on a 4dp grid.
///
/// Use these tokens directly for numeric spacing values (margins, gaps,
/// border offsets) or via [KSizedBox] and [KPadding].
abstract final class AppSpacing {
  static const double zero = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double massive = 48;
  static const double section = 64;

  // Semantic spacing tokens
  static const double screenHorizontal = lg;
  static const double screenVertical = lg;
  static const double cardPadding = lg;
  static const double cardGap = md;
  static const double listItemGap = md;
  static const double sectionGap = xxl;
  static const double inlineGap = sm;
}
