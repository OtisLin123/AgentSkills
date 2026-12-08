import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_example/app/locale/language_converter.dart';
import 'package:flutter_example/app/locale/supports_locale.dart';

class AppLocalizations {
  static final AppLocalizations _singleton = AppLocalizations._internal();
  AppLocalizations._internal();

  static AppLocalizations get instance => _singleton;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  late Map<String, dynamic> _localeStrings;

  Future<AppLocalizations> load(Locale locale) async {
    final String fileName = LanguageConverter(value: locale).toString();
    String jsonContent = await rootBundle.loadString(
      'assets/i18n/$fileName.json',
    );
    _localeStrings = json.decode(jsonContent);
    return this;
  }

  String translate(String key) {
    return _localeStrings[key] ?? '$key not found';
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return SupportsLocale().getSupportLocaleList().contains(locale);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations.instance.load(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => true;
}

extension TranslateString on String {
  String tr(BuildContext context) {
    return AppLocalizations.of(context)!.translate(this);
  }

  // 把{text} 取代為變數，因為變數可能有多個，所以才會餵List
  String re(List<String> varTo) {
    var text = this;
    RegExp exp = RegExp(r'{\w*}'); // 符合{開頭}結尾的字
    Iterable<Match> matches = exp.allMatches(this, 0);

    matches.toList().asMap().forEach((index, match) {
      text = text.replaceAll(match[0]!, varTo[index]);
    });
    return text;
  }
}
