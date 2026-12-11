import 'package:flutter_example/feature/sample_invite/domain/usecase/generate_sample_invite_code_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: the new code, made for the user and their tag', () async {
    final repository = FakeSampleRepository()..myCode = 'code-1';
    final usecase = GenerateSampleInviteCodeUsecase(
      sampleRepository: repository,
    );

    final result = await usecase.call(userId: 'user-1', userTag: 'me');

    expect(result.right?.code, 'code-1');
    expect(repository.codeCalls, ['user-1 me']);
  });

  test('Left: passes the API error through unchanged', () async {
    final repository = FakeSampleRepository()
      ..codeError = SampleApiError.unexpected;
    final usecase = GenerateSampleInviteCodeUsecase(
      sampleRepository: repository,
    );

    final result = await usecase.call(userId: 'user-1', userTag: 'me');

    expect(result.isLeft, isTrue);
    expect(result.left?.error, SampleApiError.unexpected);
  });
}
