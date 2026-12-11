import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_sheet_result.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/router/app_go_router.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet_factory.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/boot_app.dart';
import '../../repository/fake_sample_repository.dart';

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(SampleEditSheet), matching: finder);

Finder inSnackBar(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));

Finder inList(String text) => find.descendant(
  of: find.byType(SampleListView),
  matching: find.text(text),
  skipOffstage: false,
);

Finder detailTitle(String text) => find.descendant(
  of: find.byKey(const Key('sample-detail-title')),
  matching: find.text(text),
  matchRoot: true,
);

Finder get titleField => inSheet(find.byKey(const Key('sample-edit-title')));

/// Opens the sheet the way SamplePage does, on [repository], so the test
/// holds the result Future. SamplePage does not see this result, so it does
/// not reload.
Future<Future<SampleEditSheetResult>> openSheet(
  WidgetTester tester,
  FakeSampleRepository repository,
  String id,
) async {
  final future = SampleEditSheet.show(
    tester.element(find.byType(SampleListView)),
    id: id,
    create: () => createSampleEditSheetController(
      AppDependencies(sampleRepository: repository),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(SampleEditSheet), findsOneWidget);
  return future;
}

/// Opens the sheet with an item's edit button on the Sample page, the way a
/// user does, so SamplePage acts on what comes back.
Future<void> tapEdit(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(Key('sample-item-edit-$id')));
  await tester.pumpAndSettle();
  expect(find.byType(SampleEditSheet), findsOneWidget);
}

Future<void> save(WidgetTester tester, String title) async {
  await tester.enterText(titleField, title);
  await tester.tap(inSheet(find.text('Save')));
  await tester.pumpAndSettle();
}

/// Drags the sheet down by its drag handle, at the sheet's top centre.
Future<void> dragDown(WidgetTester tester) async {
  final top = tester.getRect(find.byType(BottomSheet)).topCenter;
  await tester.dragFrom(top + const Offset(0, 12), const Offset(0, 700));
  await tester.pumpAndSettle();
}

/// Taps the barrier above the sheet.
Future<void> tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(200, 20));
  await tester.pumpAndSettle();
}

/// Android back.
Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Every way of closing the sheet.
final closings = <String, Future<void> Function(WidgetTester)>{
  'drag down': dragDown,
  'tap outside': tapOutside,
  'back': back,
};

void main() {
  testWidgets('an item\'s edit button on the Sample page opens the sheet over '
      'the TabBar, loading that item', (tester) async {
    final repository = await bootApp(tester);

    await tapEdit(tester, '1');

    expect(tester.widget<TextField>(titleField).controller?.text, 'First');
    expect(repository.detailCalls, 1);
    // On the root Navigator, above the tabs.
    expect(AppGoRouter.navigatorKey.currentState!.canPop(), isTrue);
  });

  testWidgets('opened while typing: the keyboard closes before the sheet '
      'rises and does not come back when it closes', (tester) async {
    await bootApp(tester);
    await tester.showKeyboard(find.byKey(const Key('sample-search-field')));
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byKey(const Key('sample-item-edit-1')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse, reason: 'closed first');
    await tester.pumpAndSettle();
    expect(find.byType(SampleEditSheet), findsOneWidget);

    await dragDown(tester);
    expect(find.byType(SampleEditSheet), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse, reason: 'not restored');
  });

  testWidgets('a load failure shows the reason and Retry; Retry loads it', (
    tester,
  ) async {
    final repository = await bootApp(tester);
    repository.detailError = SampleApiError.notFound;

    await tapEdit(tester, '1');
    expect(inSheet(find.text('This sample no longer exists')), findsOneWidget);

    repository.detailError = null;
    await tester.tap(inSheet(find.byKey(const Key('sample-edit-retry'))));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(titleField).controller?.text, 'First');
  });

  for (final MapEntry(key: how, value: close) in closings.entries) {
    testWidgets('$how without a save returns unchanged', (tester) async {
      final repository = await bootApp(tester);
      final result = await openSheet(tester, repository, '1');

      await close(tester);

      expect(find.byType(SampleEditSheet), findsNothing);
      expect((await result).isChanged, isFalse);
    });

    testWidgets('$how without a save: the Sample page does not reload', (
      tester,
    ) async {
      final repository = await bootApp(tester);
      await tapEdit(tester, '1');

      await close(tester);

      expect(find.byType(SampleEditSheet), findsNothing);
      expect(repository.listCalls, 1, reason: 'no reload');
    });

    testWidgets('$how after a save returns changed', (tester) async {
      final repository = await bootApp(tester);
      final result = await openSheet(tester, repository, '1');
      await save(tester, 'Renamed');

      await close(tester);

      expect(find.byType(SampleEditSheet), findsNothing);
      expect((await result).isChanged, isTrue);
    });

    testWidgets('$how after a save: the Sample page reloads', (tester) async {
      final repository = await bootApp(tester);
      await tapEdit(tester, '1');
      await save(tester, 'Renamed');

      await close(tester);

      expect(repository.listCalls, 2, reason: 'one reload');
      expect(inList('Renamed'), findsOneWidget);
    });
  }

  testWidgets('a save: SnackBar on the sheet, the sheet stays with the saved '
      'title; back returns changed', (tester) async {
    final repository = await bootApp(tester);
    final result = await openSheet(tester, repository, '1');

    await save(tester, 'Renamed');

    expect(
      find.descendant(
        of: find.byType(SampleEditSheet),
        matching: find.byType(SnackBar),
      ),
      findsOneWidget,
      reason: 'on the sheet, above the barrier',
    );
    expect(inSnackBar('Saved'), findsWidgets);
    expect(
      tester
          .getRect(
            find.descendant(
              of: inSheet(find.byType(SnackBar)),
              matching: find.byType(Material),
            ),
          )
          .bottom,
      lessThanOrEqualTo(
        tester.getRect(inSheet(find.byKey(const Key('sample-edit-save')))).top,
      ),
      reason: 'above the bottom action bar, so Save can be pressed again',
    );
    expect(find.byType(SampleEditSheet), findsOneWidget, reason: 'stays');
    expect(tester.widget<TextField>(titleField).controller?.text, 'Renamed');
    expect(repository.items.first.title, 'Renamed');

    await back(tester);

    expect((await result).isChanged, isTrue);
  });

  testWidgets('while the reload runs the old list stays, with no spinner; '
      'then it shows what the server has', (tester) async {
    final repository = await bootApp(tester);
    await tapEdit(tester, '1');
    await save(tester, 'Renamed');
    final gate = Completer<void>();
    repository.holdList = gate;

    await back(tester);

    expect(repository.listCalls, 2);
    expect(inList('First'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(inList('First'), findsNothing);
    expect(inList('Renamed'), findsOneWidget);
  });

  testWidgets('two saves, then close: one reload', (tester) async {
    final repository = await bootApp(tester);
    await tapEdit(tester, '1');

    await save(tester, 'Renamed');
    await save(tester, 'Renamed again');
    await back(tester);

    expect(repository.updateCalls, 2);
    expect(repository.listCalls, 2, reason: 'one reload');
    expect(inList('Renamed again'), findsOneWidget);
  });

  testWidgets('wide: with the saved item selected, its detail reloads too', (
    tester,
  ) async {
    final repository = await bootApp(tester, size: wide);
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    expect(detailTitle('First'), findsOneWidget);
    final detailBefore = repository.detailCalls;

    await tapEdit(tester, '1');
    await save(tester, 'Renamed');
    await dragDown(tester);

    expect(detailTitle('Renamed'), findsOneWidget);
    expect(inList('Renamed'), findsOneWidget);
    // The sheet's own load, then the detail's reload.
    expect(repository.detailCalls, detailBefore + 2);
  });

  testWidgets('Loading blocks back while a save runs; closing it leaves the '
      'sheet open; back then returns changed', (tester) async {
    final repository = await bootApp(tester);
    final result = await openSheet(tester, repository, '1');
    final gate = Completer<void>();
    repository.holdUpdate = gate;

    await tester.enterText(titleField, 'Renamed');
    await tester.tap(inSheet(find.text('Save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(SampleEditSheet), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SampleEditSheet), findsOneWidget, reason: 'stays');
    expect(inSnackBar('Saved'), findsWidgets);

    await back(tester);
    expect((await result).isChanged, isTrue);
  });

  testWidgets('a failed save: the error dialog, the sheet stays; back returns '
      'unchanged and nothing reloads', (tester) async {
    final repository = await bootApp(tester);
    await tapEdit(tester, '1');
    repository.updateError = SampleApiError.notFound;

    await save(tester, 'Renamed');

    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('This sample no longer exists'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(SampleEditSheet), findsOneWidget);
    expect(titleField, findsOneWidget);

    await back(tester);

    expect(find.byType(SampleEditSheet), findsNothing);
    expect(repository.listCalls, 1, reason: 'no reload');
    expect(inList('First'), findsOneWidget);
  });

  testWidgets('a failed save returns unchanged', (tester) async {
    final repository = await bootApp(tester);
    final result = await openSheet(tester, repository, '1');
    repository.updateError = SampleApiError.notFound;
    await save(tester, 'Renamed');
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await back(tester);

    expect((await result).isChanged, isFalse);
  });

  testWidgets('the list is behind the sheet, untouched while it is open', (
    tester,
  ) async {
    final repository = await bootApp(tester);
    await tapEdit(tester, '1');
    await save(tester, 'Renamed');

    // The list changes when the sheet closes, not before.
    expect(inList('First'), findsOneWidget);
    expect(repository.listCalls, 1);
  });
}
