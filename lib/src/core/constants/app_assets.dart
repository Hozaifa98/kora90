const String imagePath = 'assets/images';

/// Represents the app assets entity/model.
class AppAssets {
  AppAssets._();
  static const String subs = '$imagePath/substitute.jpg';
  static const String noStats = '$imagePath/no_stats.png';
  static const String noFixtures = '$imagePath/no_matches.png';
  /// The single logo slot: replacing this file replaces the mark everywhere.
  static const String appLogo = '$imagePath/brand_logo.png';
  static const String appLogoWithBackground =
      '$imagePath/app_logo_with_background.png';
  static const String appLogoWithLabel = '$imagePath/app_logo_with_label.png';
}
