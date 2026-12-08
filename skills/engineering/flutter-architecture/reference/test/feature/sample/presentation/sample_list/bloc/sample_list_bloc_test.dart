import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_list_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/bloc/sample_list_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/bloc/sample_list_event.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleListBloc bloc;

  setUp(() {
    repository = FakeSampleRepository();
    bloc = SampleListBloc(
      getSampleListUsecase: GetSampleListUsecase(sampleRepository: repository),
    );
  });

  tearDown(() => bloc.close());

  test('fetch success: onDone is Right, state is succeed with items', () async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(onDone: completer));

    final result = await completer.future;
    await pumpEventQueue();

    expect(result.isRight, isTrue);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.items, hasLength(2));
  });

  test(
    'fetch failure: onDone is Left, state is failed with the error',
    () async {
      repository.listError = SampleApiError.unauthorized;
      final completer = Completer<Either<SampleApiError, void>>();
      bloc.add(SampleListFetchEvent(onDone: completer));

      final result = await completer.future;
      await pumpEventQueue();

      expect(result.left, SampleApiError.unauthorized);
      expect(bloc.state.loadStatus, LoadStatus.failed);
      expect(bloc.state.error, SampleApiError.unauthorized);
    },
  );

  test('select sets and clears the highlight', () async {
    bloc.add(SampleListSelectEvent(id: '2'));
    await pumpEventQueue();
    expect(bloc.state.selectedId, '2');

    bloc.add(SampleListSelectEvent(id: null));
    await pumpEventQueue();
    expect(bloc.state.selectedId, isNull);
  });
}
