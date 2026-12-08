import 'package:flutter/material.dart';

class LanguageConverter {
  final Locale value;

  const LanguageConverter({required this.value});

  factory LanguageConverter.fromLocale(Locale locale) =>
      LanguageConverter(value: locale);

  factory LanguageConverter.fromString(String language) => LanguageConverter(
    value: Locale(language.split('_')[0], language.split('_')[1]),
  );

  @override
  String toString() => value.toLanguageTag().replaceAll('-', '_');

  Locale toLocale() => value;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LanguageConverter && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;
}
