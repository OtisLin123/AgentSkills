import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/boot_app.dart';

Finder detailTitle(String text) => find.descendant(
  of: find.byKey(const Key('sample-detail-title')),
  matching: find.text(text),
  matchRoot: true,
);

void main() {
  testWidgets(
    'narrow: list only; a tap drills down; back returns to the list',
    (tester) async {
      await bootApp(tester);
      expect(find.byType(SampleListView), findsOneWidget);
      expect(find.byType(SampleDetailView), findsNothing);

      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(detailTitle('First'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SampleDetailView), findsNothing);
      final tile = tester.widget<ListTile>(
        find.byKey(const Key('sample-item-1')),
      );
      expect(tile.selected, isFalse);
    },
  );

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
}
