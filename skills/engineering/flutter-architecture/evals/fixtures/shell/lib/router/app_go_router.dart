import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Route paths. Build locations from these, never from string literals.
abstract final class AppRoutePath {
  static const String root = '/';
  static const String splash = '/splash';
  static const String news = '/news';
  static const String settings = '/settings';
}

/// Thin wrapper over go_router. Only `AppNavigator` calls it (R-NAV-5).
abstract final class AppGoRouter {
  static void go(BuildContext context, String location) =>
      GoRouter.of(context).go(location);

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    String location, {
    Object? extra,
  }) => GoRouter.of(context).push<T>(location, extra: extra);

  static void pop<T extends Object?>(BuildContext context, [T? result]) =>
      GoRouter.of(context).pop<T>(result);

  /// Whether [pop] has a route to return to. False for a Page opened by a
  /// cold deep link; its close method then goes to its parent (R-NAV-5).
  static bool canPop(BuildContext context) => GoRouter.of(context).canPop();
}
