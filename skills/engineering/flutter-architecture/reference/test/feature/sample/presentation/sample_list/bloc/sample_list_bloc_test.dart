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
    bloc.add(SampleListFetchEvent(keyword: null, onDone: completer));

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
      bloc.add(SampleListFetchEvent(keyword: null, onDone: completer));

      final result = await completer.future;
      await pumpEventQueue();

      expect(result.left, SampleApiError.unauthorized);
      expect(bloc.state.loadStatus, LoadStatus.failed);
      expect(bloc.state.error, SampleApiError.unauthorized);
    },
  );

  test(
    'fetch with a keyword: lists the matches and keeps the keyword',
    () async {
      final completer = Completer<Either<SampleApiError, void>>();
      bloc.add(SampleListFetchEvent(keyword: 'sec', onDone: completer));

      await completer.future;
      await pumpEventQueue();

      expect(repository.listKeywords, ['sec']);
      expect(bloc.state.items.map((e) => e.title), ['Second']);
      expect(bloc.state.keyword, 'sec');
    },
  );

  test('reload repeats the keyword in state', () async {
    final fetched = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(keyword: 'sec', onDone: fetched));
    await fetched.future;

    final reloaded = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListReloadEvent(onDone: reloaded));
    final result = await reloaded.future;
    await pumpEventQueue();

    expect(result.isRight, isTrue);
    expect(repository.listKeywords, ['sec', 'sec']);
    expect(bloc.state.items.map((e) => e.title), ['Second']);
  });

  test('an older response coming back last is ignored', () async {
    final slow = Completer<void>();
    repository.holdList = slow;
    final first = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(keyword: 'fir', onDone: first));
    await pumpEventQueue();

    repository.holdList = null;
    final second = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(keyword: 'sec', onDone: second));
    await second.future;
    await pumpEventQueue();
    expect(bloc.state.items.map((e) => e.title), ['Second']);

    slow.complete();
    final result = await first.future;
    await pumpEventQueue();

    expect(result.isRight, isTrue, reason: 'onDone still completes');
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.keyword, 'sec');
    expect(bloc.state.items.map((e) => e.title), ['Second']);
  });

  test('an older failure coming back last is ignored', () async {
    final slow = Completer<void>();
    repository.holdList = slow;
    final first = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(keyword: 'fir', onDone: first));
    await pumpEventQueue();

    repository.holdList = null;
    final second = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(keyword: 'sec', onDone: second));
    await second.future;

    repository.listError = SampleApiError.unexpected;
    slow.complete();
    final result = await first.future;
    await pumpEventQueue();

    expect(result.left, SampleApiError.unexpected);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.error, isNull);
  });

  test(
    'A → B → A: only the last A writes, even when the first A answers first',
    () async {
      final firstA = Completer<void>();
      final b = Completer<void>();
      final secondA = Completer<void>();
      final onDone = [
        for (var i = 0; i < 3; i++) Completer<Either<SampleApiError, void>>(),
      ];
      repository.holdList = firstA;
      bloc.add(SampleListFetchEvent(keyword: 'fir', onDone: onDone[0]));
      await pumpEventQueue();
      repository.holdList = b;
      bloc.add(SampleListFetchEvent(keyword: 'sec', onDone: onDone[1]));
      await pumpEventQueue();
      repository.holdList = secondA;
      bloc.add(SampleListFetchEvent(keyword: 'fir', onDone: onDone[2]));
      await pumpEventQueue();

      // The first A matches the keyword in state, yet the second A is still
      // loading: the list must keep waiting for it.
      firstA.complete();
      await onDone[0].future;
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.inProgress);
      expect(bloc.state.items, isEmpty);

      b.complete();
      await onDone[1].future;
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.inProgress);
      expect(bloc.state.items, isEmpty);

      secondA.complete();
      await onDone[2].future;
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.succeed);
      expect(bloc.state.keyword, 'fir');
      expect(bloc.state.items.map((e) => e.title), ['First']);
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
