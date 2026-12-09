import 'package:flutter/material.dart';
import 'package:flutter_example/page/splash/splash_page.dart';
import 'package:flutter_example/router/app_tab_shell.dart';
import 'package:flutter_example/router/go_router_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/boot_app.dart';

/// The AppBar title each tab's Page shows. A new [AppTab] fails to compile
/// here until the test knows its Page.
String titleOf(AppTab tab) => switch (tab) {
  AppTab.sample => 'Samples',
  AppTab.sampleInvite => 'Invites',
  AppTab.setting => 'Settings',
};

Finder appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  testWidgets('the splash leads to the first tab', (tester) async {
    await bootApp(tester, location: GoRouterPage.splash.path);
    expect(find.byType(SplashPage), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(SplashPage), findsNothing);
    expect(appBarTitle(titleOf(AppTab.values.first)), findsOneWidget);
  });

  testWidgets('each tab opens its Page', (tester) async {
    await bootApp(tester);

    for (final tab in AppTab.values) {
      await tester.tap(find.byKey(ValueKey('tab-${tab.name}')));
      await tester.pumpAndSettle();

      expect(appBarTitle(titleOf(tab)), findsOneWidget, reason: tab.name);
    }
  });

  testWidgets('tapping outside a text field closes the keyboard', (
    tester,
  ) async {
    await bootApp(tester, location: GoRouterPage.sample.path);
    final field = find.byType(TextField).first;
    await tester.tap(field);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tapAt(tester.getCenter(find.byType(AppBar).first));
    await tester.pump();

    expect(tester.testTextInput.isVisible, isFalse);
  });
}
