import 'package:flutter/widgets.dart';

sealed class AppShellEvent {
  const AppShellEvent();
}

/// Sync event: no Completer (R-BLOC-1). `null` follows the device locale.
final class AppShellLocaleChanged extends AppShellEvent {
  const AppShellLocaleChanged(this.locale);

  final Locale? locale;
}
