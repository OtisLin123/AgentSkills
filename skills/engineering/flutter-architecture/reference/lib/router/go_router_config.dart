import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_data.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_data.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_data.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/page/sample/sample_page_factory.dart';
import 'package:flutter_example/page/sample_counter/sample_counter_page.dart';
import 'package:flutter_example/page/sample_counter/sample_counter_page_factory.dart';
import 'package:flutter_example/page/sample_edit/sample_edit_page.dart';
import 'package:flutter_example/page/sample_edit/sample_edit_page_factory.dart';
import 'package:flutter_example/page/sample_invite/sample_invite_page.dart';
import 'package:flutter_example/page/sample_invite/sample_invite_page_factory.dart';
import 'package:flutter_example/page/sample_invite_code/sample_invite_code_page.dart';
import 'package:flutter_example/page/sample_invite_code/sample_invite_code_page_factory.dart';
import 'package:flutter_example/page/setting/setting_page.dart';
import 'package:flutter_example/page/splash/splash_page.dart';
import 'package:flutter_example/router/app_go_router.dart';
import 'package:flutter_example/router/app_tab_shell.dart';
import 'package:flutter_example/router/go_router_page.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet_factory.dart';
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
/// the Page calls it once, so builder re-runs never rebuild Controllers. A
/// Page that opens a bottom sheet also gets the sheet's `create` function.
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
      // Independent flows cover the TabBar and get their own top-level path.
      GoRoute(
        name: GoRouterPage.sampleEdit.name,
        path: GoRouterPage.sampleEdit.path,
        parentNavigatorKey: AppGoRouter.navigatorKey,
        builder: (context, state) {
          SampleEditPageData pageData = SampleEditPageData.fromJson({
            ...?(state.extra as Map<String, dynamic>?),
            ...state.pathParameters,
          });
          return SampleEditPage(
            create: () => createSampleEditPageController(deps),
            pageData: pageData,
          );
        },
      ),
      GoRoute(
        name: GoRouterPage.sampleCounter.name,
        path: GoRouterPage.sampleCounter.path,
        parentNavigatorKey: AppGoRouter.navigatorKey,
        builder: (context, state) => SampleCounterPage(
          create: createSampleCounterPageController,
          pageData: SampleCounterPageData.fromJson(
            state.extra as Map<String, dynamic>?,
          ),
        ),
      ),
      // A full-screen modal over the TabBar: it slides up, has a close X
      // instead of back, and no iOS swipe back.
      GoRoute(
        name: GoRouterPage.sampleInviteCode.name,
        path: GoRouterPage.sampleInviteCode.path,
        parentNavigatorKey: AppGoRouter.navigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: SampleInviteCodePage(
            // Login state lives in AppController; read here, passed down.
            create: () => createSampleInviteCodePageController(
              deps,
              userId: AppController.instance.userId,
              userTag: AppController.instance.userTag,
            ),
            pageData: SampleInviteCodePageData.fromJson(
              state.extra as Map<String, dynamic>?,
            ),
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppTabShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: GoRouterPage.sample.name,
                path: GoRouterPage.sample.path,
                pageBuilder: (context, state) => _samplePage(deps, state),
              ),
              GoRoute(
                name: GoRouterPage.sampleDetail.name,
                path: GoRouterPage.sampleDetail.path,
                pageBuilder: (context, state) => _samplePage(deps, state),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: GoRouterPage.sampleInvite.name,
                path: GoRouterPage.sampleInvite.path,
                // Login state lives in AppController; the Router reads it
                // here and passes it down, so nothing below reads it.
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: SampleInvitePage(
                    create: () => createSampleInvitePageController(
                      deps,
                      userId: AppController.instance.userId,
                    ),
                    // For the Sample Edit sheet it opens after a code.
                    createEditSheet: () =>
                        createSampleEditSheetController(deps),
                  ),
                ),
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

/// `/sample` and `/sample/:id` share one page key, so moving between them
/// updates the same SamplePage instead of building a new one.
Page<void> _samplePage(AppDependencies deps, GoRouterState state) {
  return NoTransitionPage(
    key: const ValueKey('sample'),
    child: SamplePage(
      create: () => createSamplePageController(deps),
      // For the Sample Edit sheet it opens: called once per opening.
      createEditSheet: () => createSampleEditSheetController(deps),
      routeId: state.pathParameters['id'],
    ),
  );
}
