import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_manage_type.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: sends the userId, the invite and the wire value', () async {
    final repository = FakeSampleRepository();
    final usecase = ManageSampleInviteUsecase(sampleRepository: repository);

    final result = await usecase.call(
      userId: 'user-1',
      inviteId: 'invite-1',
      manageType: SampleInviteManageType.accept,
    );

    expect(result.isRight, isTrue);
    expect(repository.manageInviteUserIds, ['user-1']);
    expect(repository.manageInviteCalls, ['invite-1:ACCEPT']);
  });

  test('Right: decline sends DECLINE', () async {
    final repository = FakeSampleRepository();
    final usecase = ManageSampleInviteUsecase(sampleRepository: repository);

    await usecase.call(
      userId: 'user-1',
      inviteId: 'invite-2',
      manageType: SampleInviteManageType.decline,
    );

    expect(repository.manageInviteCalls, ['invite-2:DECLINE']);
  });

  test('Left: passes the API error through unchanged', () async {
    final repository = FakeSampleRepository()
      ..manageInviteError = SampleInviteApiError.badRequest;
    final usecase = ManageSampleInviteUsecase(sampleRepository: repository);

    final result = await usecase.call(
      userId: 'user-1',
      inviteId: 'invite-1',
      manageType: SampleInviteManageType.accept,
    );

    expect(result.left?.error, SampleInviteApiError.badRequest);
  });
}
