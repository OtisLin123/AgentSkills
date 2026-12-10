import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_view.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleEditController controller;

  // Built inside the test body: a BLoC made in setUp lives outside the
  // test's fake-async zone, and its events never run during pump().
  Future<void> pumpLoaded(
    WidgetTester tester,
    VoidCallback onSaved, {
    SampleApiError? detailError,
  }) async {
    repository = FakeSampleRepository()..detailError = detailError;
    controller = SampleEditController(
      bloc: SampleEditBloc(
        getSampleUsecase: GetSampleUsecase(sampleRepository: repository),
        updateSampleUsecase: UpdateSampleUsecase(sampleRepository: repository),
      ),
      converter: SampleApiErrorConvertUsecase(),
    );
    addTearDown(controller.dispose);
    controller.load('1');
    await tester.pumpWidget(
      localizedApp(SampleEditView(controller: controller, onSaved: onSaved)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the title field shows the loaded title; typing reaches the '
      'Controller', (tester) async {
    await pumpLoaded(tester, () {});
    final title = find.byKey(const Key('sample-edit-title'));
    expect(tester.widget<TextField>(title).controller?.text, 'First');

    await tester.enterText(title, 'New');
    await tester.pump();

    expect(controller.bloc.state.title, 'New');
    expect(controller.titleController?.text, 'New');
  });

  testWidgets(
    'save: Loading shows while the save runs, closes, then onSaved runs',
    (tester) async {
      var savedCalls = 0;
      var loadingWhenSaved = true;
      await pumpLoaded(tester, () {
        savedCalls++;
        // Popped (its exit animation may still run), so nothing is above
        // the View any more.
        loadingWhenSaved = Navigator.of(
          tester.element(find.byType(SampleEditView)),
        ).canPop();
      });
      final gate = Completer<void>();
      repository.holdUpdate = gate;

      await tester.enterText(find.byKey(const Key('sample-edit-title')), 'New');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(savedCalls, 0);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(savedCalls, 1);
      expect(loadingWhenSaved, isFalse, reason: 'Loading closes first');
      expect(repository.items.first.title, 'New');
    },
  );

  testWidgets('save failure: error dialog with the reason, no onSaved', (
    tester,
  ) async {
    var savedCalls = 0;
    await pumpLoaded(tester, () => savedCalls++);
    repository.updateError = SampleApiError.notFound;

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('This sample no longer exists'), findsOneWidget);
    expect(savedCalls, 0);
  });

  testWidgets('a failed load shows the reason and Retry; Retry loads it', (
    tester,
  ) async {
    await pumpLoaded(tester, () {}, detailError: SampleApiError.notFound);
    expect(find.text('This sample no longer exists'), findsOneWidget);

    repository.detailError = null;
    await tester.tap(find.byKey(const Key('sample-edit-retry')));
    await tester.pumpAndSettle();

    final title = find.byKey(const Key('sample-edit-title'));
    expect(tester.widget<TextField>(title).controller?.text, 'First');
  });
}
