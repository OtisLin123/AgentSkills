import 'dart:ui';

class AppShellState {
  AppShellState({required this.locale, this.userId = ''});

  final Locale locale;

  /// The signed-in user's id; empty when nobody is signed in.
  final String userId;

  AppShellState copyWith({Locale? locale, String? userId}) {
    return AppShellState(
      locale: locale ?? this.locale,
      userId: userId ?? this.userId,
    );
  }
}
