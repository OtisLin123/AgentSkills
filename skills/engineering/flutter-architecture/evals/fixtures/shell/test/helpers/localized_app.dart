import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:news_app/app/locale/app_localizations.dart';

/// Wraps [child] in a `MaterialApp` with the app's string tables, for View
/// and widget tests. Pump it, then `pump()` once more so the tables load
/// (`pumpAndSettle` never returns while a spinner is animating).
Widget localizedApp(Widget child, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    );
