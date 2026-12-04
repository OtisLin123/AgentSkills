import 'package:flutter/widgets.dart';

/// App-wide shell state. One concrete class with `copyWith` (R-STATE-1).
class AppShellState {
  const AppShellState({this.locale});

  /// Selected locale; `null` follows the device locale.
  final Locale? locale;

  /// Pass `locale: () => null` to clear the selection (R-STATE-4).
  AppShellState copyWith({Locale? Function()? locale}) =>
      AppShellState(locale: locale != null ? locale() : this.locale);
}
