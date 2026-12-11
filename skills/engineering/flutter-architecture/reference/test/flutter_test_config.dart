import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/no_camera.dart';

/// AppLocalizations loads the string tables through rootBundle's cache. A
/// cached Future belongs to the previous test's zone and never completes in
/// the next one, so clear the cache before each test. No test has a camera:
/// every test starts with the scanner plugin answering "denied".
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(rootBundle.clear);
  setUp(denyCamera);
  await testMain();
}
