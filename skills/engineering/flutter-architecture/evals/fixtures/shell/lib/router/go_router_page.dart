import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// `Page` builders for go_router routes, so every route gets a stable
/// `pageKey` and the same transition style.
abstract final class GoRouterPage {
  /// Platform transition (iOS swipe-back, Android predictive back).
  static Page<void> material(GoRouterState state, Widget child) =>
      MaterialPage<void>(key: state.pageKey, name: state.name, child: child);

  /// No transition, for tab roots and the splash hand-off.
  static Page<void> noTransition(GoRouterState state, Widget child) =>
      NoTransitionPage<void>(
        key: state.pageKey,
        name: state.name,
        child: child,
      );
}
