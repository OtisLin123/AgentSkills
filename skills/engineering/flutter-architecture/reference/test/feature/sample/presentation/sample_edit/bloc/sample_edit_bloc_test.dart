import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/bloc/sample_edit_event.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleEditBloc bloc;

  setUp(() async {
    repository = FakeSampleRepository();
    bloc = SampleEditBloc(
      getSampleUsecase: GetSampleUsecase(sampleRepository: repository),
      updateSampleUsecase: UpdateSampleUsecase(sampleRepository: repository),
    );
    final loaded = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditFetchEvent(id: '1', onDone: loaded));
    await loaded.future;
    await pumpEventQueue();
  });

  tearDown(() => bloc.close());

  test('fetch fills the item and the title', () {
    expect(bloc.state.item?.title, 'First');
    expect(bloc.state.title, 'First');
  });

  test('save success: onDone is Right, state holds the saved item', () async {
    bloc.add(SampleEditTitleChangeEvent(title: 'Renamed'));
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditSaveEvent(onDone: completer));

    expect((await completer.future).isRight, isTrue);
    await pumpEventQueue();
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.item?.title, 'Renamed');
    expect(repository.items.first.title, 'Renamed');
  });

  test('a save in flight leaves loadStatus alone', () async {
    final gate = Completer<void>();
    repository.holdUpdate = gate;
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditSaveEvent(onDone: completer));
    await pumpEventQueue();

    expect(bloc.state.loadStatus, LoadStatus.succeed);

    gate.complete();
    await completer.future;
  });

  test('save failure: onDone is Left, the item and loadStatus stay', () async {
    repository.updateError = SampleApiError.badRequest;
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditSaveEvent(onDone: completer));

    expect((await completer.future).left, SampleApiError.badRequest);
    await pumpEventQueue();
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.error, isNull);
    expect(bloc.state.item?.title, 'First');
  });

  test('fetch keeps the id asked for', () {
    expect(bloc.state.sampleId, '1');
  });

  test('reload after a failed fetch loads the same id again', () async {
    repository.detailError = SampleApiError.notFound;
    final failed = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditFetchEvent(id: '2', onDone: failed));
    expect((await failed.future).isLeft, isTrue);
    await pumpEventQueue();
    expect(bloc.state.loadStatus, LoadStatus.failed);

    repository.detailError = null;
    final reloaded = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditReloadEvent(onDone: reloaded));

    expect((await reloaded.future).isRight, isTrue);
    await pumpEventQueue();
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.item?.title, 'Second');
    expect(bloc.state.error, isNull);
  });
}
