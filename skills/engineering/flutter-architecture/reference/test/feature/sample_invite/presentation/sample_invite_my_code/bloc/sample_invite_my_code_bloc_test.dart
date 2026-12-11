import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/generate_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/bloc/sample_invite_my_code_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/bloc/sample_invite_my_code_event.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleInviteMyCodeBloc bloc;

  setUp(() {
    repository = FakeSampleRepository();
    bloc = SampleInviteMyCodeBloc(
      generateSampleInviteCodeUsecase: GenerateSampleInviteCodeUsecase(
        sampleRepository: repository,
      ),
    );
  });

  tearDown(() => bloc.close());

  Future<Either<SampleApiError, void>> fetch() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteMyCodeFetchEvent(
        userId: 'user-1',
        userTag: 'me',
        onDone: completer,
      ),
    );
    return completer.future;
  }

  test('success: onDone is Right, state is succeed with the code', () async {
    repository.myCode = 'code-1';

    expect((await fetch()).isRight, isTrue);
    await pumpEventQueue();

    expect(repository.codeCalls, ['user-1 me']);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.code?.code, 'code-1');
  });

  test('failure: onDone is Left, state is failed with the error', () async {
    repository.codeError = SampleApiError.unexpected;

    expect((await fetch()).left, SampleApiError.unexpected);
    await pumpEventQueue();

    expect(bloc.state.loadStatus, LoadStatus.failed);
    expect(bloc.state.error, SampleApiError.unexpected);
  });

  test('a new code: the old one stays on screen until it arrives', () async {
    repository.myCode = 'code-1';
    await fetch();
    await pumpEventQueue();

    repository
      ..myCode = 'code-2'
      ..holdCode = Completer<void>();
    final done = fetch();
    await pumpEventQueue();
    expect(bloc.state.loadStatus, LoadStatus.inProgress);
    expect(bloc.state.code?.code, 'code-1');

    repository.holdCode?.complete();
    await done;
    await pumpEventQueue();
    expect(bloc.state.code?.code, 'code-2');
    expect(repository.codeCalls, hasLength(2));
  });

  test('two requests overlap: only the newest writes its answer', () async {
    final first = Completer<void>();
    repository
      ..myCode = 'code-old'
      ..holdCode = first;
    final older = fetch();
    await pumpEventQueue();

    repository
      ..myCode = 'code-new'
      ..holdCode = null;
    await fetch();
    await pumpEventQueue();
    expect(bloc.state.code?.code, 'code-new');

    // The older one answers late, with the code it was making.
    first.complete();
    expect((await older).isRight, isTrue);
    await pumpEventQueue();
    expect(bloc.state.code?.code, 'code-new');
    expect(bloc.state.loadStatus, LoadStatus.succeed);
  });
}
