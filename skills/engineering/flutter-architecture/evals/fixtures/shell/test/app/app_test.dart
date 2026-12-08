import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/app_dependencies.dart';

import '../helpers/boot_app.dart';

void main() {
  testWidgets('boots on the News tab, and the Setting tab opens', (tester) async {
    await bootApp(tester, deps: AppDependencies());

    expect(find.text('News'), findsWidgets);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-setting')));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
  });
}
