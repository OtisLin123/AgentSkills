import 'dart:ui';

abstract class AppShellEvent {}

class AppShellSetLocaleEvent extends AppShellEvent {
  AppShellSetLocaleEvent({required this.locale});

  final Locale locale;
}

class AppShellSetUserIdEvent extends AppShellEvent {
  AppShellSetUserIdEvent({required this.userId});

  final String userId;
}

class AppShellSetUserTagEvent extends AppShellEvent {
  AppShellSetUserTagEvent({required this.userTag});

  final String userTag;
}
