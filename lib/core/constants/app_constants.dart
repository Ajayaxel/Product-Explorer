/// Application-wide non-visual constants (API URLs live in [ApiEndpoints]).
abstract final class AppConstants {
  static const String appName = 'Product Explorer';
  static const Duration apiTimeout = Duration(seconds: 12);
  static const Duration defaultAnimationDuration = Duration(milliseconds: 250);
  static const Duration snackBarDuration = Duration(seconds: 3);
}
