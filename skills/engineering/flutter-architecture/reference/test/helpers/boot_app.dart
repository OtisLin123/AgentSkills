import 'package:flutter/material.dart';
import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

import '../repository/fake_sample_repository.dart';

const narrow = Size(400, 800);
const wide = Size(1000, 800);

/// Pumps the real app on a fake repository, for Page tests.
Future<FakeSampleRepository> bootApp(
  WidgetTester tester, {
  Size size = narrow,
  String location = '/sample',
  FakeSampleRepository? repository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = repository ?? FakeSampleRepository();
  await tester.pumpWidget(
    AppWidget(
      deps: AppDependencies(sampleRepository: repo),
      initialLocation: location,
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
}
