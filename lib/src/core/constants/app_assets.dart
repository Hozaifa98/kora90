import 'package:flutter/material.dart';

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
  /// The same artwork redrawn for a light field: the ring keeps its colour and
  /// only the white parts turn near-black, so the mark never disappears.
  static const String appMarkLight = 'assets/brand/kora90-mark-light.png';
  static const String appLockupLight = 'assets/brand/kora90-lockup-light.png';
  /// The wordmark alone, cut from the lockup: the name is always set in his
  /// artwork, in Latin letters, whatever language the app is in.
  static const String appWordmark = 'assets/brand/kora90-wordmark.png';
  static const String appWordmarkLight = 'assets/brand/kora90-wordmark-light.png';

  /// The mark that reads on the current theme.
  static String markFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? appMark : appMarkLight;

  /// The lockup that reads on the current theme.
  static String lockupFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? appLockup : appLockupLight;

  /// The wordmark that reads on the current theme.
  static String wordmarkFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? appWordmark
      : appWordmarkLight;
  static const String appLogo = appMark;
  static const String appLogoWithBackground =
      '$imagePath/app_logo_with_background.png';
  static const String appLogoWithLabel = '$imagePath/app_logo_with_label.png';
}
