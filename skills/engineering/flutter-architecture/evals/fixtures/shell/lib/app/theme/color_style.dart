import 'package:flutter/material.dart';

/// The app's palette. The only place a colour value is written down; every
/// other file reaches a colour through `lightTheme` or, for a colour the theme
/// does not apply, through `ColorStyle.xxx`.
class ColorStyle {
  ColorStyle._();

  /// Filled buttons, text and outlined button labels, focused input borders,
  /// progress indicators.
  static const Color primary = Color(0xFF2F6F73);

  /// Selected navigation destination indicator.
  static const Color primarySubtle = Color(0xFFD6E8E9);

  /// Text and icons on `primary` and `error` fills.
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Accents that sit beside `primary`: secondary containers and chips.
  static const Color secondary = Color(0xFFC9853A);

  /// Scaffold background behind every page.
  static const Color background = Color(0xFFF6F7F8);

  /// App bars, dialogs, the navigation bar, the system navigation bar.
  static const Color surface = Color(0xFFFFFFFF);

  /// Body text, titles, app bar text, and the snack bar background.
  static const Color textPrimary = Color(0xFF1F2933);

  /// Hints, subtitles, unselected navigation labels and icons.
  static const Color textSecondary = Color(0xFF5F6B76);

  /// Dividers, input borders, outlined button borders.
  static const Color divider = Color(0xFFE1E5E9);

  /// Error text, error input borders.
  static const Color error = Color(0xFFC4473A);
}
