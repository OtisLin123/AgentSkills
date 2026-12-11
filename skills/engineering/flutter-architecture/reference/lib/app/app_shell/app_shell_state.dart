import 'dart:ui';

class AppShellState {
  AppShellState({required this.locale, this.userId = '', this.userTag = ''});

  final Locale locale;

  /// The signed-in user's id; empty when nobody is signed in.
  final String userId;

  /// The signed-in user's own tag (their handle, shown to others); empty
  /// when nobody is signed in.
  final String userTag;

  AppShellState copyWith({Locale? locale, String? userId, String? userTag}) {
    return AppShellState(
      locale: locale ?? this.locale,
      userId: userId ?? this.userId,
      userTag: userTag ?? this.userTag,
    );
  }
}
