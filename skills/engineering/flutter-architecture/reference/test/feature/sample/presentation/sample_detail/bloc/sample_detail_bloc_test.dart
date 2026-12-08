import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/bloc/sample_detail_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/bloc/sample_detail_event.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late SampleDetailBloc bloc;

  setUp(() {
    bloc = SampleDetailBloc(
      getSampleUsecase: GetSampleUsecase(
        sampleRepository: FakeSampleRepository(),
      ),
    );
  });

  tearDown(() => bloc.close());

  test(
    'fetch success: onDone is Right, state is succeed with the item',
    () async {
      final completer = Completer<Either<SampleApiError, void>>();
      bloc.add(SampleDetailFetchEvent(id: '1', onDone: completer));

      expect((await completer.future).isRight, isTrue);
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.succeed);
      expect(bloc.state.item?.title, 'First');
    },
  );

  test(
    'fetch failure: onDone is Left, state is failed with the error',
    () async {
      final completer = Completer<Either<SampleApiError, void>>();
      bloc.add(SampleDetailFetchEvent(id: 'missing', onDone: completer));

      expect((await completer.future).left, SampleApiError.notFound);
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.failed);
      expect(bloc.state.error, SampleApiError.notFound);
    },
  );

  test('clear returns to the placeholder', () async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleDetailFetchEvent(id: '1', onDone: completer));
    await completer.future;
    bloc.add(SampleDetailClearEvent());
    await pumpEventQueue();

    expect(bloc.state.hasSelection, isFalse);
  });
}
