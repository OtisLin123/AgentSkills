import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/get_sample_invite_list_usecase.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_event.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late SampleInviteListBloc bloc;

  setUp(() {
    repository = FakeSampleRepository();
    bloc = SampleInviteListBloc(
      getSampleInviteListUsecase: GetSampleInviteListUsecase(
        sampleRepository: repository,
      ),
      manageSampleInviteUsecase: ManageSampleInviteUsecase(
        sampleRepository: repository,
      ),
    );
  });

  tearDown(() => bloc.close());

  Future<void> fetch() async {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(SampleInviteListFetchEvent(userId: 'user-1', onDone: completer));
    await completer.future;
    await pumpEventQueue();
  }

  test('fetch success: onDone is Right, state is succeed with items', () async {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(SampleInviteListFetchEvent(userId: 'user-1', onDone: completer));

    final result = await completer.future;
    await pumpEventQueue();

    expect(result.isRight, isTrue);
    expect(repository.inviteListUserIds, ['user-1']);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.items, hasLength(2));
  });

  test(
    'fetch failure: onDone is Left, state is failed with the error',
    () async {
      repository.inviteListError = SampleInviteApiError.unauthorized;
      final completer = Completer<Either<SampleInviteApiError, void>>();
      bloc.add(SampleInviteListFetchEvent(userId: 'user-1', onDone: completer));

      final result = await completer.future;
      await pumpEventQueue();

      expect(result.left, SampleInviteApiError.unauthorized);
      expect(bloc.state.loadStatus, LoadStatus.failed);
      expect(bloc.state.error, SampleInviteApiError.unauthorized);
    },
  );

  test('accept success: the invite leaves the list, no refetch', () async {
    await fetch();
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(
      SampleInviteListAcceptEvent(
        userId: 'user-1',
        id: 'invite-1',
        onDone: completer,
      ),
    );

    expect((await completer.future).isRight, isTrue);
    await pumpEventQueue();
    expect(repository.manageInviteUserIds, ['user-1']);
    expect(repository.manageInviteCalls, ['invite-1:ACCEPT']);
    expect(repository.inviteListUserIds, hasLength(1));
    expect(bloc.state.items.map((e) => e.id), ['invite-2']);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
  });

  test('decline success: the invite leaves the list', () async {
    await fetch();
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(
      SampleInviteListDeclineEvent(
        userId: 'user-1',
        id: 'invite-2',
        onDone: completer,
      ),
    );

    expect((await completer.future).isRight, isTrue);
    await pumpEventQueue();
    expect(repository.manageInviteCalls, ['invite-2:DECLINE']);
    expect(bloc.state.items.map((e) => e.id), ['invite-1']);
    expect(bloc.state.loadStatus, LoadStatus.succeed);
  });

  test('a write in flight leaves loadStatus alone', () async {
    await fetch();
    final gate = Completer<void>();
    repository.holdManageInvite = gate;
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(
      SampleInviteListAcceptEvent(
        userId: 'user-1',
        id: 'invite-1',
        onDone: completer,
      ),
    );
    await pumpEventQueue();

    expect(bloc.state.loadStatus, LoadStatus.succeed);
    expect(bloc.state.items, hasLength(2));

    gate.complete();
    await completer.future;
  });

  test(
    'accept failure: onDone is Left, the list and loadStatus stay',
    () async {
      await fetch();
      repository.manageInviteError = SampleInviteApiError.unexpected;
      final completer = Completer<Either<SampleInviteApiError, void>>();
      bloc.add(
        SampleInviteListAcceptEvent(
          userId: 'user-1',
          id: 'invite-1',
          onDone: completer,
        ),
      );

      expect((await completer.future).left, SampleInviteApiError.unexpected);
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.succeed);
      expect(bloc.state.error, isNull);
      expect(bloc.state.items, hasLength(2));
    },
  );

  test(
    'decline failure: onDone is Left, the list and loadStatus stay',
    () async {
      await fetch();
      repository.manageInviteError = SampleInviteApiError.notFound;
      final completer = Completer<Either<SampleInviteApiError, void>>();
      bloc.add(
        SampleInviteListDeclineEvent(
          userId: 'user-1',
          id: 'invite-2',
          onDone: completer,
        ),
      );

      expect((await completer.future).left, SampleInviteApiError.notFound);
      await pumpEventQueue();
      expect(bloc.state.loadStatus, LoadStatus.succeed);
      expect(bloc.state.items, hasLength(2));
    },
  );
}
