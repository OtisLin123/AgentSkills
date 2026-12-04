import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../app/app_dependencies.dart';
import '../page/news/news_page.dart';
import '../page/settings/settings_page.dart';
import '../page/splash/splash_page.dart';
import 'app_go_router.dart';
import 'app_tab_shell.dart';
import 'go_router_page.dart';

/// Builds the app's [GoRouter]. One instance per `App`.
///
/// Route builders only build the Page widget from route parameters and the
/// shell child (R-COMP-3). Page factories run inside each Page's
/// `State.initState`, never here (R-COMP-2).
class GoRouterConfig {
  GoRouterConfig({required this.deps, required String initialLocation}) {
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutePath.root,
          redirect: (context, state) => AppRoutePath.splash,
        ),
        GoRoute(
          path: AppRoutePath.splash,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) =>
              GoRouterPage.noTransition(state, SplashPage(deps: deps)),
        ),
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state, navigationShell) =>
              AppTabShell(navigationShell: navigationShell),
          // Branch order matches AppTab.values.
          branches: [
            StatefulShellBranch(
              navigatorKey: _newsNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutePath.news,
                  pageBuilder: (context, state) =>
                      GoRouterPage.noTransition(state, const NewsPage()),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _settingsNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutePath.settings,
                  pageBuilder: (context, state) =>
                      GoRouterPage.noTransition(state, const SettingsPage()),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  final AppDependencies deps;

  /// Independent flows (login, checkout, modal forms) set this as their
  /// `parentNavigatorKey` so they cover the TabBar (R-NAV-4).
  final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  final GlobalKey<NavigatorState> _newsNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'news',
  );
  final GlobalKey<NavigatorState> _settingsNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'settings');

  late final GoRouter router;
}
