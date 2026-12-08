import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// AppLocalizations loads the string tables through rootBundle's cache. A
/// cached Future belongs to the previous test's zone and never completes in
/// the next one, so clear the cache before each test.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(rootBundle.clear);
  await testMain();
}
