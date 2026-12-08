import 'dart:ui';

class AppShellState {
  AppShellState({required this.locale});

  final Locale locale;

  AppShellState copyWith({Locale? locale}) {
    return AppShellState(locale: locale ?? this.locale);
  }
}
