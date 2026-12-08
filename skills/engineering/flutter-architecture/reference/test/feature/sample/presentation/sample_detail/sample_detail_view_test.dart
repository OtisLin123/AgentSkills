import 'package:flutter/material.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/bloc/sample_detail_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/bloc/sample_detail_state.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

/// Records the intents the View sends.
class FakeSampleDetailController implements SampleDetailController {
  FakeSampleDetailController(SampleDetailState state)
    : bloc = SampleDetailBloc(
        getSampleUsecase: GetSampleUsecase(
          sampleRepository: FakeSampleRepository(),
        ),
        initialState: state,
      );

  @override
  final SampleDetailBloc bloc;
  @override
  final converter = SampleApiErrorConvertUsecase();

  int retryCalls = 0;

  @override
  void retry() => retryCalls++;

  @override
  String errorKey(SampleApiError? error) =>
      converter.message(error ?? converter.unknownError);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    FakeSampleDetailController controller, {
    ValueChanged<String>? onEditTap,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        SampleDetailView(
          controller: controller,
          onEditTap: onEditTap ?? (_) {},
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('nothing selected shows the placeholder', (tester) async {
    await pumpView(tester, FakeSampleDetailController(SampleDetailState()));
    expect(find.text('Select a sample'), findsOneWidget);
  });

  testWidgets('loading shows a spinner', (tester) async {
    await pumpView(
      tester,
      FakeSampleDetailController(
        SampleDetailState(sampleId: '1', loadStatus: LoadStatus.inProgress),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failed shows the converter message and retry calls retry()', (
    tester,
  ) async {
    final controller = FakeSampleDetailController(
      SampleDetailState(
        sampleId: '9',
        loadStatus: LoadStatus.failed,
        error: SampleApiError.notFound,
      ),
    );
    await pumpView(tester, controller);

    expect(find.text('This sample no longer exists'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(controller.retryCalls, 1);
  });

  testWidgets('loaded shows the item and Edit reports its id', (tester) async {
    String? edited;
    await pumpView(
      tester,
      FakeSampleDetailController(
        SampleDetailState(
          sampleId: '7',
          loadStatus: LoadStatus.succeed,
          item: SampleEntities(
            id: '7',
            title: 'Seven',
            someType: SomeTypeEnum.type2,
          ),
        ),
      ),
      onEditTap: (id) => edited = id,
    );

    expect(find.text('Seven'), findsOneWidget);
    expect(find.text('TYPE2'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    expect(edited, '7');
  });
}
