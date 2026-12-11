import 'package:flutter/material.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_list_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/bloc/sample_list_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/bloc/sample_list_state.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

/// Records the intents the View sends.
class FakeSampleListController implements SampleListController {
  FakeSampleListController(SampleListState state)
    : bloc = SampleListBloc(
        getSampleListUsecase: GetSampleListUsecase(
          sampleRepository: FakeSampleRepository(),
        ),
        initialState: state,
      );

  @override
  final SampleListBloc bloc;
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
    FakeSampleListController controller, {
    ValueChanged<String>? onItemTap,
    ValueChanged<String>? onEditTap,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        SampleListView(
          controller: controller,
          onItemTap: onItemTap ?? (_) {},
          onEditTap: onEditTap ?? (_) {},
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('loading shows a spinner', (tester) async {
    await pumpView(tester, FakeSampleListController(SampleListState()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failed shows the fixed heading, then the converter message; '
      'retry calls retry()', (tester) async {
    final controller = FakeSampleListController(
      SampleListState(
        loadStatus: LoadStatus.failed,
        error: SampleApiError.unauthorized,
      ),
    );
    await pumpView(tester, controller);

    expect(find.text('Failed to load'), findsOneWidget);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Failed to load')).dy,
      lessThan(
        tester.getTopLeft(find.text('Something went wrong. Please try again.')).dy,
      ),
      reason: 'the heading comes first',
    );
    await tester.tap(find.text('Retry'));
    expect(controller.retryCalls, 1);
  });

  testWidgets('empty shows the empty text', (tester) async {
    await pumpView(
      tester,
      FakeSampleListController(SampleListState(loadStatus: LoadStatus.succeed)),
    );
    expect(find.text('No samples yet'), findsOneWidget);
  });

  testWidgets('items render and a tap reports the id', (tester) async {
    String? tapped;
    await pumpView(
      tester,
      FakeSampleListController(
        SampleListState(
          loadStatus: LoadStatus.succeed,
          items: [
            SampleEntities(
              id: '7',
              title: 'Seven',
              someType: SomeTypeEnum.type1,
            ),
          ],
        ),
      ),
      onItemTap: (id) => tapped = id,
    );

    await tester.tap(find.text('Seven'));
    expect(tapped, '7');
  });

  testWidgets('an item\'s edit button reports its id, not a tap', (
    tester,
  ) async {
    String? tapped;
    String? edited;
    await pumpView(
      tester,
      FakeSampleListController(
        SampleListState(
          loadStatus: LoadStatus.succeed,
          items: [
            SampleEntities(
              id: '7',
              title: 'Seven',
              someType: SomeTypeEnum.type1,
            ),
          ],
        ),
      ),
      onItemTap: (id) => tapped = id,
      onEditTap: (id) => edited = id,
    );

    await tester.tap(find.byKey(const Key('sample-item-edit-7')));
    expect(edited, '7');
    expect(tapped, isNull);
  });

  testWidgets('a reload keeps the items on screen, with no spinner', (
    tester,
  ) async {
    await pumpView(
      tester,
      FakeSampleListController(
        SampleListState(
          loadStatus: LoadStatus.inProgress,
          items: [
            SampleEntities(
              id: '7',
              title: 'Seven',
              someType: SomeTypeEnum.type1,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Seven'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
