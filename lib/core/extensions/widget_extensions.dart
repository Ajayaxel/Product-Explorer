import 'package:flutter/widgets.dart';

import '../widgets/k_padding.dart';

/// Concise padding and alignment extensions on [Widget].
extension WidgetExtensions on Widget {
  Widget withPadding(EdgeInsetsGeometry padding) =>
      Padding(padding: padding, child: this);

  Widget padAll(double value) =>
      Padding(padding: KPadding.all(value), child: this);

  Widget padSymmetric({double h = 0, double v = 0}) =>
      Padding(padding: KPadding.symmetric(h: h, v: v), child: this);

  Widget padScreen() => Padding(padding: KPadding.screen, child: this);

  Widget centered() => Center(child: this);
}
