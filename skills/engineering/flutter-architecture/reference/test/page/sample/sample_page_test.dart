import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/router/app_go_router.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/boot_app.dart';

Finder detailTitle(String text) => find.descendant(
  of: find.byKey(const Key('sample-detail-title')),
  matching: find.text(text),
  matchRoot: true,
);

String location(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(SamplePage)),
).routeInformationProvider.value.uri.path;

Future<void> openFirst(WidgetTester tester) async {
  await tester.tap(find.text('First'));
  await tester.pumpAndSettle();
  expect(detailTitle('First'), findsOneWidget);
}

void expectBackOnList(WidgetTester tester) {
  expect(find.byType(SampleDetailView), findsNothing);
  final tile = tester.widget<ListTile>(find.byKey(const Key('sample-item-1')));
  expect(tile.selected, isFalse);
  expect(location(tester), '/sample');
}

Finder get searchField => find.byKey(const Key('sample-search-field'));

/// The Loading dialog sits on the root Navigator, above the tabs.
Finder inErrorDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

bool loadingShown() => AppGoRouter.navigatorKey.currentState!.canPop();

void main() {
  testWidgets('narrow: list only; a tap pushes the detail', (tester) async {
    await bootApp(tester);
    expect(find.byType(SampleListView), findsOneWidget);
    expect(find.byType(SampleDetailView), findsNothing);
    await openFirst(tester);
  });

  testWidgets('wide: list and detail side by side; a tap loads in place', (
    tester,
  ) async {
    await bootApp(tester, size: wide);
    expect(find.byType(SampleListView), findsOneWidget);
    expect(find.text('Select a sample'), findsOneWidget);

    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(detailTitle('Second'), findsOneWidget);
    expect(find.byType(SampleListView), findsOneWidget);
  });

  testWidgets('wide → narrow keeps the selection, with one fetch', (
    tester,
  ) async {
    final repository = await bootApp(tester, size: wide);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();

    setSize(tester, narrow);
    await tester.pumpAndSettle();

    expect(detailTitle('Second'), findsOneWidget);
    expect(repository.detailCalls, 1);
  });

  testWidgets('wide: system back does not throw', (tester) async {
    await bootApp(tester, size: wide);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SampleListView), findsOneWidget);
  });

  testWidgets('cold deep link to a detail', (tester) async {
    await bootApp(tester, location: '/sample/2');
    expect(detailTitle('Second'), findsOneWidget);
  });

  testWidgets('a saved edit reloads list and detail', (tester) async {
    await bootApp(tester);
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('sample-edit-title')),
      'Renamed',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(detailTitle('Renamed'), findsOneWidget);
  });

  testWidgets('leaving the editor without a save reloads nothing', (
    tester,
  ) async {
    final repository = await bootApp(tester);
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    // The editor fetched the item too, so count from here, not from boot.
    final listBefore = repository.listCalls;
    final detailBefore = repository.detailCalls;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sample-edit-title')), findsNothing);
    expect(repository.listCalls, listBefore);
    expect(repository.detailCalls, detailBefore);
  });

  testWidgets('the counter result comes back to the caller', (tester) async {
    await bootApp(tester);
    await tester.tap(find.text('Counter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('add'));
    await tester.tap(find.text('add'));
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Counter returned 2'), findsOneWidget);
  });

  testWidgets('narrow: the URL follows the selection', (tester) async {
    await bootApp(tester);
    await openFirst(tester);
    expect(location(tester), '/sample/1');
  });

  testWidgets('narrow: AppBar back returns to the list', (tester) async {
    await bootApp(tester);
    await openFirst(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expectBackOnList(tester);
  });

  testWidgets('narrow: Android back returns to the list', (tester) async {
    await bootApp(tester);
    await openFirst(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectBackOnList(tester);
  });

  testWidgets('narrow: iOS swipe back returns to the list', (tester) async {
    await bootApp(tester);
    await openFirst(tester);

    await tester.dragFrom(const Offset(5, 400), const Offset(390, 0));
    await tester.pumpAndSettle();
    expectBackOnList(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('narrow: the detail stays filled while it slides out', (
    tester,
  ) async {
    await bootApp(tester);
    await openFirst(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(milliseconds: 100));
    expect(detailTitle('First'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('narrow → wide with the detail open shows both', (tester) async {
    await bootApp(tester);
    await openFirst(tester);

    setSize(tester, wide);
    await tester.pumpAndSettle();
    expect(find.byType(SampleListView), findsOneWidget);
    expect(detailTitle('First'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('tapping the Sample tab again returns to the list', (
    tester,
  ) async {
    await bootApp(tester);
    await openFirst(tester);

    await tester.tap(find.byKey(const ValueKey('tab-sample')));
    await tester.pumpAndSettle();
    expectBackOnList(tester);
  });

  testWidgets('a deep link while alive selects in place', (tester) async {
    await bootApp(tester);
    await openFirst(tester);

    GoRouter.of(tester.element(find.byType(SamplePage))).go('/sample/2');
    await tester.pumpAndSettle();
    expect(detailTitle('Second'), findsOneWidget);
    final tile = tester.widget<ListTile>(
      find.byKey(const Key('sample-item-2'), skipOffstage: false),
    );
    expect(tile.selected, isTrue);
  });

  testWidgets('search: typing then Search filters the list', (tester) async {
    final repository = await bootApp(tester);

    await tester.enterText(searchField, 'sec');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(repository.listKeywords.last, 'sec');
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  testWidgets('search: Clear empties the field, drops focus and shows all', (
    tester,
  ) async {
    final repository = await bootApp(tester, size: wide);
    await tester.enterText(searchField, 'sec');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(repository.listKeywords.last, isNull);
    final field = tester.widget<TextField>(searchField);
    expect(field.controller?.text, '');
    expect(field.focusNode?.hasFocus, isFalse, reason: 'Clear ends the search');
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('refresh: Loading stays up until list and detail both reloaded', (
    tester,
  ) async {
    final repository = await bootApp(tester, size: wide);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    final gate = Completer<void>();
    repository.holdList = gate;

    await tester.tap(find.byKey(const Key('sample-refresh')));
    await tester.pump();
    await tester.pump();
    expect(loadingShown(), isTrue);
    expect(repository.listCalls, 2);
    expect(repository.detailCalls, 2);

    gate.complete();
    await tester.pumpAndSettle();
    expect(loadingShown(), isFalse);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('refresh with nothing selected reloads only the list', (
    tester,
  ) async {
    final repository = await bootApp(tester);

    await tester.tap(find.byKey(const Key('sample-refresh')));
    await tester.pumpAndSettle();
    expect(repository.listCalls, 2);
    expect(repository.detailCalls, 0);
    expect(loadingShown(), isFalse);
  });

  testWidgets('refresh: a failing list shows one error dialog', (tester) async {
    final repository = await bootApp(tester);
    repository.listError = SampleApiError.unexpected;

    await tester.tap(find.byKey(const Key('sample-refresh')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(
      inErrorDialog('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('refresh: a failing detail shows its own reason', (tester) async {
    final repository = await bootApp(tester, size: wide);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    repository.detailError = SampleApiError.notFound;

    await tester.tap(find.byKey(const Key('sample-refresh')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(inErrorDialog('This sample no longer exists'), findsOneWidget);
  });

  testWidgets('refresh: both failing still shows one error dialog', (
    tester,
  ) async {
    final repository = await bootApp(tester, size: wide);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    repository.listError = SampleApiError.unexpected;
    repository.detailError = SampleApiError.notFound;

    await tester.tap(find.byKey(const Key('sample-refresh')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });
}
