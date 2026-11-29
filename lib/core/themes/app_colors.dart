import 'package:flutter/material.dart';

/// Raw color palette.
///
/// Only the theme layer (`lib/core/themes/`) should read these directly.
/// UI code must go through `context.colors` (ColorScheme) or
/// `context.chatColors` (ChatColors) so a palette change stays in one place.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Neutrals (pure neutral greys, no hue, so the yellow stays clean)
  // ---------------------------------------------------------------------------
  static const Color black = Color(0xFF0A0A0A); // base / scaffold
  static const Color surfaceLowest = Color(0xFF050505);
  static const Color surfaceLow = Color(0xFF111111);
  static const Color surface = Color(0xFF161616); // bars, cards
  static const Color surfaceHigh = Color(0xFF202020); // inputs, received bubble
  static const Color surfaceHighest = Color(0xFF2B2B2B); // chips, dialogs, menus

  static const Color outline = Color(0xFF737373); // 4.2:1 on black, input borders
  static const Color outlineVariant = Color(0xFF2B2B2B); // dividers

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFA3A3A3); // 7.8:1 on black
  static const Color white = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------
  /// Main yellow. Fills with BLACK content on top (12.9:1 vs black).
  /// Never put white on it (1.5:1).
  static const Color yellow = Color(0xFFFACC15);

  /// Yellow text / icons on dark backgrounds (15:1 vs black).
  static const Color yellowLight = Color(0xFFFDE047);

  /// Yellow usable on light surfaces (inverse snackbars, etc).
  static const Color yellowDark = Color(0xFFA16207);

  static const Color yellowDeep = Color(0xFF422006);
  static const Color yellowPale = Color(0xFFFEF9C3);

  /// Warm amber accent, black content on top (9.2:1).
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDeep = Color(0xFF451A03);
  static const Color amberPale = Color(0xFFFEF3C7);

  // ---------------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF22C55E);

  /// Error text / icons on dark backgrounds.
  static const Color error = Color(0xFFF87171);

  /// Destructive fills with white text on top (4.8:1).
  static const Color errorStrong = Color(0xFFDC2626);

  /// Error icon on top of the yellow sent bubble (3.9:1 on the amber end).
  static const Color errorOnYellow = Color(0xFF991B1B);
}
