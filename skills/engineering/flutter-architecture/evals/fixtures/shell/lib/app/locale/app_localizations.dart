import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// String table loaded from `assets/i18n/<locale>.json`.
///
/// Lookup order: `<language>_<country>.json`, then `<language>.json`, then
/// `en.json`. A missing key renders as the key itself.
class AppLocalizations {
  AppLocalizations(this.locale, this._strings);

  final Locale locale;
  final Map<String, String> _strings;

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('zh', 'TW'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations.delegate is missing.');
    return localizations ?? AppLocalizations(const Locale('en'), const {});
  }

  /// The text for [key], with each `{name}` placeholder replaced from
  /// [args]. A missing key returns the key itself.
  String tr(String key, [Map<String, String> args = const {}]) {
    var text = _strings[key] ?? key;
    args.forEach((name, value) => text = text.replaceAll('{$name}', value));
    return text;
  }

  static Future<AppLocalizations> load(
    Locale locale, {
    AssetBundle? bundle,
  }) async {
    final assets = bundle ?? rootBundle;
    final country = locale.countryCode;
    final candidates = <String>[
      if (country != null && country.isNotEmpty)
        '${locale.languageCode}_$country',
      locale.languageCode,
      'en',
    ];
    for (final name in candidates) {
      try {
        // Uncached: the delegate result is already cached by Localizations,
        // and a cached Future can outlive the zone that created it (tests).
        final raw = await assets.loadString(
          'assets/i18n/$name.json',
          cache: false,
        );
        final decoded = json.decode(raw) as Map<String, dynamic>;
        return AppLocalizations(
          locale,
          decoded.map((key, value) => MapEntry(key, '$value')),
        );
      } on FlutterError {
        continue;
      }
    }
    return AppLocalizations(locale, const {});
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Convenience lookup: `context.tr('tab.news')`,
/// `context.tr('news.list.count', {'count': '3'})`.
extension AppLocalizationsX on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      AppLocalizations.of(this).tr(key, args);
}
