import 'package:flutter/widgets.dart';

import 'bloc/app_shell_bloc.dart';
import 'bloc/app_shell_event.dart';

/// Owns app-shell intents (locale). Plain class (R-CTRL-1).
class AppController {
  AppController(this.bloc);

  final AppShellBloc bloc;

  void init() {}

  /// Sync local intent (R-CTRL-3). `null` follows the device locale.
  void changeLocale(Locale? locale) => bloc.add(AppShellLocaleChanged(locale));

  Locale? get locale => bloc.state.locale;

  Future<void> dispose() => bloc.close();
}
