import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/get_sample_invite_list_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: maps every DTO to an entity', () async {
    final usecase = GetSampleInviteListUsecase(
      sampleRepository: FakeSampleRepository(),
    );

    final result = await usecase.call(userId: 'user-1');

    expect(result.isRight, isTrue);
    final items = result.right ?? [];
    expect(items.map((e) => e.title), ['Join First', 'Join Second']);
    expect(items.first.sampleId, '1');
    expect(items.first.fromName, 'Alice');
    expect(items.first.status, SampleInviteStatus.pending);
  });

  test('Right: passes the userId to the repository', () async {
    final repository = FakeSampleRepository();
    final usecase = GetSampleInviteListUsecase(sampleRepository: repository);

    await usecase.call(userId: 'user-1');

    expect(repository.inviteListUserIds, ['user-1']);
  });

  test('Left: passes the API error through unchanged', () async {
    final repository = FakeSampleRepository()
      ..inviteListError = SampleApiError.unauthorized;
    final usecase = GetSampleInviteListUsecase(sampleRepository: repository);

    final result = await usecase.call(userId: 'user-1');

    expect(result.isLeft, isTrue);
    expect(result.left?.error, SampleApiError.unauthorized);
  });
}
