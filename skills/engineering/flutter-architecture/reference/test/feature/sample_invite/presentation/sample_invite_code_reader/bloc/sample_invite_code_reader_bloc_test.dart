import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_event.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleInviteCodeReaderBloc bloc;

  /// A short retry delay, so a test can wait it out.
  const retryDelay = Duration(milliseconds: 20);

  SampleInviteCodeReaderBloc build() => SampleInviteCodeReaderBloc(
    resolveSampleInviteCodeUsecase: ResolveSampleInviteCodeUsecase(
      sampleRepository: repository,
    ),
    retryDelay: retryDelay,
  );

  setUp(() {
    repository = FakeSampleRepository();
    bloc = build();
  });

  tearDown(() => bloc.close());

  Future<Either<SampleApiError, void>> resolve(String code) {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteCodeReaderResolveEvent(
        userId: 'user-1',
        userTag: 'me',
        code: code,
        onDone: completer,
      ),
    );
    return completer.future;
  }

  test('a pending invite\'s code: onDone is Right, the invite is in state '
      'with its status', () async {
    expect((await resolve('code-alice')).isRight, isTrue);
    await pumpEventQueue();

    expect(repository.codeParameterCalls, ['user-1 code-alice']);
    expect(repository.inviteFromCalls, ['user-1 alice']);
    expect(bloc.state.resolveStatus, LoadStatus.succeed);
    expect(bloc.state.resolved?.id, 'invite-1');
    expect(bloc.state.resolved?.fromName, 'Alice');
    expect(bloc.state.resolved?.status, SampleInviteStatus.pending);
  });

  test('an accepted invite\'s code carries its status', () async {
    await resolve('code-carol');
    await pumpEventQueue();

    expect(bloc.state.resolved?.status, SampleInviteStatus.accepted);
  });

  test('an expired code: onDone is Left, nothing resolved, the code is '
      'rejected', () async {
    repository.codeParameterError = SampleApiError.codeExpired;

    expect((await resolve('code-alice')).left, SampleApiError.codeExpired);
    await pumpEventQueue();

    expect(bloc.state.resolveStatus, LoadStatus.failed);
    expect(bloc.state.resolved, isNull);
    expect(bloc.state.rejectedCode, 'code-alice');
    expect(repository.inviteFromCalls, isEmpty);
  });

  test('the user\'s own code: Left ownCode, the code is rejected', () async {
    expect((await resolve('code-me')).left, SampleApiError.ownCode);
    await pumpEventQueue();

    expect(bloc.state.resolved, isNull);
    expect(bloc.state.rejectedCode, 'code-me');
    expect(repository.inviteFromCalls, isEmpty);
  });

  test('a failed second call fails the resolve', () async {
    repository.inviteFromError = SampleApiError.unexpected;

    expect((await resolve('code-alice')).left, SampleApiError.unexpected);
    await pumpEventQueue();
    expect(bloc.state.resolveStatus, LoadStatus.failed);
    expect(bloc.state.resolved, isNull);
  });

  test('the rejected code is not tried again; another code is', () async {
    await resolve('nobody');
    await pumpEventQueue();
    expect(bloc.state.rejectedCode, 'nobody');

    expect((await resolve('nobody')).isRight, isTrue);
    expect(repository.codeParameterCalls, ['user-1 nobody']);

    await resolve('code-alice');
    await pumpEventQueue();
    expect(repository.codeParameterCalls, [
      'user-1 nobody',
      'user-1 code-alice',
    ]);
    expect(bloc.state.resolved?.id, 'invite-1');
  });

  test(
    'while a code resolves, and after one resolved, codes are ignored',
    () async {
      repository.holdCodeParameter = Completer<void>();
      final first = resolve('code-alice');
      await pumpEventQueue();
      expect(bloc.state.resolveStatus, LoadStatus.inProgress);

      expect((await resolve('code-carol')).isRight, isTrue);
      repository.holdCodeParameter?.complete();
      await first;
      await pumpEventQueue();

      await resolve('code-carol');
      await pumpEventQueue();
      expect(repository.codeParameterCalls, ['user-1 code-alice']);
      expect(bloc.state.resolved?.id, 'invite-1');
    },
  );

  test(
    'a code that is itself bad stays rejected after the retry delay',
    () async {
      await resolve('nobody');
      await Future<void>.delayed(retryDelay * 3);

      expect(bloc.state.rejectedCode, 'nobody');
      await resolve('nobody');
      expect(repository.codeParameterCalls, ['user-1 nobody']);
    },
  );

  test('a failure that is not the code\'s (a lost connection) is tried again '
      'after the retry delay, not before', () async {
    repository.codeParameterError = SampleApiError.unknown;
    expect((await resolve('code-alice')).left, SampleApiError.unknown);
    await pumpEventQueue();
    expect(bloc.state.rejectedCode, 'code-alice');

    expect((await resolve('code-alice')).isRight, isTrue);
    expect(repository.codeParameterCalls, ['user-1 code-alice']);

    await Future<void>.delayed(retryDelay * 3);
    expect(bloc.state.rejectedCode, isNull);
    repository.codeParameterError = null;
    expect((await resolve('code-alice')).isRight, isTrue);
    await pumpEventQueue();
    expect(repository.codeParameterCalls, [
      'user-1 code-alice',
      'user-1 code-alice',
    ]);
    expect(bloc.state.resolved?.id, 'invite-1');
  });

  test('a code rejected meanwhile is not cleared by an older retry', () async {
    repository.codeParameterError = SampleApiError.unknown;
    await resolve('code-alice');
    await pumpEventQueue();
    repository.codeParameterError = SampleApiError.codeExpired;
    await resolve('code-carol');
    await Future<void>.delayed(retryDelay * 3);

    expect(bloc.state.rejectedCode, 'code-carol');
  });

  test('closing with a retry pending is fine', () async {
    repository.codeParameterError = SampleApiError.unknown;
    await resolve('code-alice');
    await bloc.close();
    await Future<void>.delayed(retryDelay * 3);
  });
}
