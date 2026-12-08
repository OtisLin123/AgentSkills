import 'package:flutter/widgets.dart';

/// Hands the shell's child routes the builders for their content, so the
/// router never builds a module View itself.
class SamplePageScope extends InheritedWidget {
  const SamplePageScope({
    super.key,
    required this.buildList,
    required this.buildDetail,
    required super.child,
  });

  final WidgetBuilder buildList;
  final WidgetBuilder buildDetail;

  static SamplePageScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SamplePageScope>();
    if (scope == null) {
      throw FlutterError('SamplePageScope.of() outside the Sample shell');
    }
    return scope;
  }

  @override
  bool updateShouldNotify(SamplePageScope oldWidget) =>
      buildList != oldWidget.buildList || buildDetail != oldWidget.buildDetail;
}
