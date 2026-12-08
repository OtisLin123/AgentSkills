import 'package:flutter/material.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

const narrow = Size(400, 800);
const wide = Size(1000, 800);

/// Pumps the real app, for Page tests. Pass [deps] built on test fakes.
Future<void> bootApp(
  WidgetTester tester, {
  required AppDependencies deps,
  Size size = narrow,
  String location = '/news',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AppWidget(deps: deps, initialLocation: location));
  await tester.pumpAndSettle();
}

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
}
