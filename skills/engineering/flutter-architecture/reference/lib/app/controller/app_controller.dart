import 'dart:ui';

import 'package:flutter_example/app/app_shell/app_shell_bloc.dart';
import 'package:flutter_example/app/app_shell/app_shell_event.dart';

class AppController {
  static AppController? _instance;
  static AppController get instance => _instance ??= AppController();

  late AppShellBloc appShellBloc;

  void init({required AppShellBloc appShellBloc}) {
    this.appShellBloc = appShellBloc;
  }

  void dispose() {
    appShellBloc.close();
  }

  void setLocale(Locale locale) {
    appShellBloc.add(AppShellSetLocaleEvent(locale: locale));
  }

  /// The signed-in user's id. Sign-in sets it; this app has no sign-in, so it
  /// stays empty unless a test sets it. The Router reads it when it builds a
  /// Page that needs it and passes it into the Page factory; no Page, View,
  /// Controller, BLoC or UseCase reads it here.
  String get userId => appShellBloc.state.userId;

  void setUserId(String userId) {
    appShellBloc.add(AppShellSetUserIdEvent(userId: userId));
  }
}
