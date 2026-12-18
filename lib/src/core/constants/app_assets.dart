const String imagePath = 'assets/images';

/// Represents the app assets entity/model.
class AppAssets {
  AppAssets._();
  static const String subs = '$imagePath/substitute.jpg';
  static const String noStats = '$imagePath/no_stats.png';
  static const String noFixtures = '$imagePath/no_matches.png';
  /// The owner's logo. The mark (ring only) is used where it must stay legible
  /// at small sizes; the lockup (with the wordmark) on splash and framing.
  static const String appMark = 'assets/brand/kora90-mark.png';
  static const String appLockup = 'assets/brand/kora90-lockup.png';
  static const String appLogo = appMark;
  static const String appLogoWithBackground =
      '$imagePath/app_logo_with_background.png';
  static const String appLogoWithLabel = '$imagePath/app_logo_with_label.png';
}
