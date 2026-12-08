import 'package:flutter/widgets.dart';
import 'package:news_app/router/app_go_router.dart';
import 'package:news_app/router/go_router_page.dart';

/// The only place Pages navigate through: one typed method per destination.
/// Route names and path parameters appear only here.
abstract final class AppNavigator {
  /// The News tab. Replaces the stack, e.g. leaving splash.
  static void openNews(BuildContext context) {
    AppGoRouter.instance.navigate(context: context, page: GoRouterPage.news);
  }
}
