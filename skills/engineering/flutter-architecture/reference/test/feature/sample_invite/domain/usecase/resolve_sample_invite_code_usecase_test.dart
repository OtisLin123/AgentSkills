import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;
  late ResolveSampleInviteCodeUsecase usecase;

  setUp(() {
    repository = FakeSampleRepository();
    usecase = ResolveSampleInviteCodeUsecase(sampleRepository: repository);
  });

  Future<Either<ApiFailure<SampleApiError>, SampleInviteEntities>> resolve(
    String code,
  ) => usecase.call(userId: 'user-1', userTag: 'me', code: code);

  test('Right: whose code it is, then their pending invite, mapped field by '
      'field', () async {
    final result = await resolve('code-alice');

    final invite = result.right;
    expect(invite?.id, 'invite-1');
    expect(invite?.sampleId, '1');
    expect(invite?.title, 'Join First');
    expect(invite?.fromName, 'Alice');
    expect(invite?.status, SampleInviteStatus.pending);
    expect(repository.codeParameterCalls, ['user-1 code-alice']);
    expect(repository.inviteFromCalls, ['user-1 alice']);
  });

  test('Right: an accepted invite', () async {
    final result = await resolve('code-carol');

    expect(result.right?.status, SampleInviteStatus.accepted);
  });

  test('Right: a status this app does not know becomes unknown', () async {
    repository
      ..codeTags['code-eve'] = 'eve'
      ..acceptedInvites['eve'] = SampleInviteDto(
        id: 'invite-5',
        sampleId: '1',
        title: 'Join First',
        fromName: 'Eve',
        status: 'ARCHIVED',
      );

    final result = await resolve('code-eve');

    expect(result.right?.status, SampleInviteStatus.unknown);
  });

  test('Left: an unknown code is codeNotFound, with no second call', () async {
    final result = await resolve('nobody');

    expect(result.left?.error, SampleApiError.codeNotFound);
    expect(repository.inviteFromCalls, isEmpty);
  });

  test('Left: passes the first API\'s error through unchanged', () async {
    repository.codeParameterError = SampleApiError.codeExpired;

    final result = await resolve('code-alice');

    expect(result.left?.error, SampleApiError.codeExpired);
    expect(repository.inviteFromCalls, isEmpty);
  });

  test('Left: the user\'s own code is ownCode, with no second call', () async {
    final result = await resolve('code-me');

    expect(result.left?.error, SampleApiError.ownCode);
    expect(repository.inviteFromCalls, isEmpty);
  });

  test('Left: passes the second API\'s error through unchanged', () async {
    repository.inviteFromError = SampleApiError.notFound;

    final result = await resolve('code-alice');

    expect(result.left?.error, SampleApiError.notFound);
  });
}
