import 'package:flutter/material.dart';

/// Design-system corner radius tokens and reusable [BorderRadius] presets.
abstract final class AppRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static const BorderRadius circularXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius circularSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius circularMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius circularLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius circularXl = BorderRadius.all(Radius.circular(xl));

  // Semantic radius presets
  static const BorderRadius card = circularLg;
  static const BorderRadius button = circularMd;
  static const BorderRadius input = circularMd;
  static const BorderRadius chip = BorderRadius.all(Radius.circular(full));
  static const BorderRadius bottomSheet = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
