import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/app.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/router/app_go_router.dart';

void main() {
  const deps = AppDependencies();

  Finder page(String name) => find.byKey(ValueKey('${name}_page'));

  testWidgets('starts on the News tab when initialLocation is /news', (
    tester,
  ) async {
    await tester.pumpWidget(
      const App(deps: deps, initialLocation: AppRoutePath.news),
    );
    await tester.pumpAndSettle();

    expect(page('news'), findsOneWidget);
    expect(page('splash'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey('tab_news')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab_settings')), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
  });

  testWidgets('tapping the Settings tab shows the static Settings page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const App(deps: deps, initialLocation: AppRoutePath.news),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('tab_settings')));
    await tester.pumpAndSettle();

    expect(page('settings'), findsOneWidget);
    expect(
      find.descendant(of: page('settings'), matching: find.text('Settings')),
      findsWidgets,
    );
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);

    await tester.tap(find.byKey(const ValueKey('tab_news')));
    await tester.pumpAndSettle();
    expect(page('news'), findsOneWidget);
  });

  testWidgets('starts on the Settings tab when initialLocation is /settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      const App(deps: deps, initialLocation: AppRoutePath.settings),
    );
    await tester.pumpAndSettle();

    expect(page('settings'), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);
  });

  testWidgets('cold start shows splash, then the first tab (News)', (
    tester,
  ) async {
    await tester.pumpWidget(const App(deps: deps));
    await tester.pump();

    expect(page('splash'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(page('splash'), findsNothing);
    expect(page('news'), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
  });

  testWidgets('/ redirects to splash', (tester) async {
    await tester.pumpWidget(
      const App(deps: deps, initialLocation: AppRoutePath.root),
    );
    await tester.pump();

    expect(page('splash'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(page('news'), findsOneWidget);
  });
}
