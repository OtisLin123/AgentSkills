import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_result_data.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/page/sample_edit/sample_edit_page.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/boot_app.dart';

void main() {
  Future<Future<SampleEditPageResultData>> openEditor(
    WidgetTester tester,
  ) async {
    final future = AppNavigator.openSampleEdit(
      tester.element(find.byType(SamplePage)),
      sampleId: '1',
    );
    await tester.pumpAndSettle();
    expect(find.byType(SampleEditPage), findsOneWidget);
    return future;
  }

  testWidgets('save → success dialog → leaves with saved', (tester) async {
    await bootApp(tester);
    final result = await openEditor(tester);

    await tester.enterText(find.byKey(const Key('sample-edit-title')), 'New');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(find.byType(SampleEditPage), findsNothing);
    final data = await result;
    expect(data.isSaved, isTrue);
    expect(data.sampleId, '1');
  });

  testWidgets('plain back leaves with unchanged', (tester) async {
    await bootApp(tester);
    final result = await openEditor(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect((await result).isSaved, isFalse);
  });

  testWidgets(
    'back is blocked while the save runs; afterwards it leaves saved',
    (tester) async {
      final repository = await bootApp(tester);
      final result = await openEditor(tester);
      final gate = Completer<void>();
      repository.holdUpdate = gate;

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump();
      await tester.binding.handlePopRoute();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SampleEditPage), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);

      // Back on the success dialog closes it, and the Page then leaves.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(SampleEditPage), findsNothing);
      expect((await result).isSaved, isTrue);
    },
  );

  testWidgets('iOS swipe back is blocked while the save runs', (tester) async {
    final repository = await bootApp(tester);
    await openEditor(tester);
    final gate = Completer<void>();
    repository.holdUpdate = gate;

    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump();
    await tester.dragFrom(const Offset(5, 400), const Offset(390, 0));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(SampleEditPage), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('cold deep link: leaving after a save goes to the Sample tab', (
    tester,
  ) async {
    await bootApp(tester, location: '/sample-edit/1');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(find.byType(SamplePage), findsOneWidget);
  });
}
