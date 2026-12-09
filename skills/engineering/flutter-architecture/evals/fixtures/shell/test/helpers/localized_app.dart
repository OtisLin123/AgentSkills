import 'package:flutter/material.dart';
import 'package:news_app/app/locale/app_localizations.dart';
import 'package:news_app/app/locale/supports_locale.dart';
import 'package:news_app/app/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Wraps a View in a `MaterialApp` with the app's string tables and theme.
/// Pump it, then `pump()` once more so the tables load.
Widget localizedApp(Widget child, {Locale locale = const Locale('en', 'US')}) {
  return MaterialApp(
    theme: lightTheme,
    locale: locale,
    supportedLocales: SupportsLocale().getSupportLocaleList(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}
