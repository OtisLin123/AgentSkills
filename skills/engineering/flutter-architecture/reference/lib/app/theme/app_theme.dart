import 'package:flutter/material.dart';
import 'package:flutter_example/app/theme/color_style.dart';

/// The app's one `ThemeData`, built only from `ColorStyle`.
///
/// Widgets get their look from this theme first: a `FilledButton`, `AppBar`,
/// `AlertDialog` or `TextField` is written without colours and picks them up
/// here. A widget uses `ColorStyle.xxx` directly only for a colour the theme
/// does not cover. When a widget kind starts needing the same override in
/// more than one place, add its default here instead.
ThemeData get lightTheme {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: ColorStyle.primary,
    onPrimary: ColorStyle.onPrimary,
    primaryContainer: ColorStyle.primarySubtle,
    onPrimaryContainer: ColorStyle.textPrimary,
    secondary: ColorStyle.secondary,
    onSecondary: ColorStyle.onPrimary,
    error: ColorStyle.error,
    onError: ColorStyle.onPrimary,
    surface: ColorStyle.surface,
    onSurface: ColorStyle.textPrimary,
    onSurfaceVariant: ColorStyle.textSecondary,
    outline: ColorStyle.divider,
    outlineVariant: ColorStyle.divider,
  );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: ColorStyle.divider),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: ColorStyle.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: ColorStyle.surface,
      foregroundColor: ColorStyle.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ColorStyle.primary,
        foregroundColor: ColorStyle.onPrimary,
        shape: buttonShape,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorStyle.primary,
        foregroundColor: ColorStyle.onPrimary,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorStyle.primary,
        side: const BorderSide(color: ColorStyle.divider),
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ColorStyle.primary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ColorStyle.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: ColorStyle.textPrimary,
      contentTextStyle: TextStyle(color: ColorStyle.surface),
      actionTextColor: ColorStyle.primarySubtle,
      behavior: SnackBarBehavior.floating,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ColorStyle.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: ColorStyle.primarySubtle,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? ColorStyle.primary
              : ColorStyle.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          color: states.contains(WidgetState.selected)
              ? ColorStyle.textPrimary
              : ColorStyle.textSecondary,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: ColorStyle.divider,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorStyle.surface,
      hintStyle: const TextStyle(color: ColorStyle.textSecondary),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: ColorStyle.primary, width: 2),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: ColorStyle.error),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: ColorStyle.error, width: 2),
      ),
    ),
  );
}
