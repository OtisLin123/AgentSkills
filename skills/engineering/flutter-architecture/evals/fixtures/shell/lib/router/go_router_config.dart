import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/page/news/news_page.dart';
import 'package:news_app/page/setting/setting_page.dart';
import 'package:news_app/page/splash/splash_page.dart';
import 'package:news_app/router/app_go_router.dart';
import 'package:news_app/router/app_tab_shell.dart';
import 'package:news_app/router/go_router_page.dart';
import 'package:go_router/go_router.dart';

class _RouteLogger extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final from = previousRoute?.settings.name ?? 'unknown';
    final to = route.settings.name ?? 'dialog/overlay';
    if (kDebugMode) {
      debugPrint('🌐 路由推送: $from -> $to');
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final from = route.settings.name ?? 'dialog/overlay';
    final to = previousRoute?.settings.name ?? 'unknown';
    if (kDebugMode) {
      debugPrint('🔙 路由弹出: $from -> $to');
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (kDebugMode) {
      debugPrint(
        '🔄 路由替换: ${oldRoute?.settings.name} -> ${newRoute?.settings.name}',
      );
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (kDebugMode) {
      debugPrint('🗑️ 路由移除: ${route.settings.name}');
    }
  }
}

/// Route builders only build the Page. They hand it a `create` function;
/// the Page calls it once, so builder re-runs never rebuild Controllers.
GoRouter createGoRouter({
  required AppDependencies deps,
  String? initialLocation,
}) {
  return GoRouter(
    navigatorKey: AppGoRouter.navigatorKey,
    initialLocation: initialLocation ?? GoRouterPage.splash.path,
    observers: [_RouteLogger()],
    redirect: (context, state) {
      return null;
    },
    routes: [
      GoRoute(
        name: GoRouterPage.splash.name,
        path: GoRouterPage.splash.path,
        builder: (context, state) => SplashPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppTabShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: GoRouterPage.news.name,
                path: GoRouterPage.news.path,
                pageBuilder: (context, state) =>
                    NoTransitionPage(key: state.pageKey, child: NewsPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: GoRouterPage.setting.name,
                path: GoRouterPage.setting.path,
                pageBuilder: (context, state) =>
                    NoTransitionPage(key: state.pageKey, child: SettingPage()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
