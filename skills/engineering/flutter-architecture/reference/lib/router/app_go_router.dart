import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_example/router/go_router_page.dart';
import 'package:go_router/go_router.dart';

class AppGoRouter {
  AppGoRouter._();

  static final AppGoRouter instance = AppGoRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // 获取当前路由路径
  String getCurrentPath(BuildContext context) {
    return GoRouterState.of(context).uri.path;
  }

  // 获取当前路由名称
  String? getCurrentRouteName(BuildContext context) {
    return GoRouterState.of(context).name;
  }

  // 检查当前是否在指定路径
  bool isCurrentPath(BuildContext context, String path) {
    return GoRouterState.of(context).uri.path == path;
  }

  Future<T?> push<T>({
    required BuildContext context,
    required GoRouterPage page,
    Map<String, String> pathParameters = const {},
    Object? params,
  }) async {
    return await context.pushNamed(
      page.name,
      pathParameters: pathParameters,
      extra: params,
    );
  }

  bool canPop(BuildContext context) {
    return GoRouter.of(context).canPop();
  }

  void pop<T>(BuildContext context, {T? pageResult}) {
    Navigator.of(context).pop(pageResult);
  }

  void popAll({required BuildContext context}) {
    while (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void popAllAndNavigate({
    required BuildContext context,
    required GoRouterPage page,
    Object? params,
  }) {
    if (AppGoRouter.navigatorKey.currentContext == null) return;
    final router = GoRouter.of(AppGoRouter.navigatorKey.currentContext!);

    while (router.canPop()) {
      router.pop();
    }

    /// 避免跳轉失敗，等待動畫完成後再跳轉
    Timer(Duration(milliseconds: 300), () {
      router.goNamed(page.name, extra: params);
    });
  }

  void popAndNavigate({
    required BuildContext context,
    required GoRouterPage page,
    Object? params,
  }) {
    if (AppGoRouter.navigatorKey.currentContext == null) return;
    final router = GoRouter.of(AppGoRouter.navigatorKey.currentContext!);

    if (router.canPop()) {
      router.pop();
    }

    /// 避免跳轉失敗，等待動畫完成後再跳轉
    Timer(Duration(milliseconds: 300), () {
      router.goNamed(page.name, extra: params);
    });
  }

  /// Dialogs open on the root navigator (`showDialog` default), so close
  /// them there, also from inside a shell's child route. Only dialogs: a
  /// bottom sheet below them (`ModalBottomSheetRoute`, also a `PopupRoute`)
  /// stays open.
  void popAllDialog(BuildContext context) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route is! RawDialogRoute);
  }

  void replace({
    required BuildContext context,
    required GoRouterPage page,
    Object? params,
  }) {
    context.replaceNamed(page.name, extra: params);
  }

  void pushAll(BuildContext context, List<GoRouterPage> pages) {
    for (var page in pages) {
      context.pushNamed(page.name);
    }
  }

  void navigate({
    required BuildContext context,
    required GoRouterPage page,
    Map<String, String> pathParameters = const {},
    Object? params,
  }) {
    context.goNamed(page.name, pathParameters: pathParameters, extra: params);
  }

  void navigateAndPush({
    required BuildContext context,
    required GoRouterPage navigate,
    required GoRouterPage push,
    Object? navigateParams,
    Object? pushParams,
  }) {
    context.goNamed(navigate.name, extra: navigateParams);
    context.pushNamed(push.name, extra: pushParams);
  }
}
