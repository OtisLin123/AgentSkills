import 'dart:ui';

import 'package:news_app/app/app_shell/app_shell_bloc.dart';
import 'package:news_app/app/app_shell/app_shell_event.dart';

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
}
