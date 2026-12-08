import 'dart:ui';

abstract class AppShellEvent {}

class AppShellSetLocaleEvent extends AppShellEvent {
  AppShellSetLocaleEvent({required this.locale});

  final Locale locale;
}
