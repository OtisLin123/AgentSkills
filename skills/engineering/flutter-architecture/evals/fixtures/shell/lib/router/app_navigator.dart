import 'package:flutter/widgets.dart';

import 'app_go_router.dart';

/// The only navigation entry point (R-NAV-5): one typed method per
/// destination. Only Pages call it; Views and Controllers never navigate.
///
/// A destination's parameters are the target's PageData fields and its return
/// type is the target's PageResult or `Future<void>` (R-NAV-6). For a Page
/// that returns a result, create a `ResultHolder` per push, pass it through the
/// PageData, and fall back to `holder.value` and then the Page's declared back
/// value when the push completes with `null` (R-NAV-7).
abstract final class AppNavigator {
  /// The News tab (the first tab). Replaces the stack, e.g. leaving splash.
  static Future<void> openNews(BuildContext context) async =>
      AppGoRouter.go(context, AppRoutePath.news);
}
