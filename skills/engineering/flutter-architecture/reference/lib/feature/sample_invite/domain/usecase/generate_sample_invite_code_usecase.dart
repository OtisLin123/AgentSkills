import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_code_entities.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class GenerateSampleInviteCodeUsecase {
  final ISampleRepository sampleRepository;
  GenerateSampleInviteCodeUsecase({required this.sampleRepository});

  /// A new invite code for [userId], whose own tag is [userTag].
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeEntities>> call({
    required String userId,
    required String userTag,
  }) async {
    final result = await sampleRepository.generateSampleInviteCode(
      userId: userId,
      userTag: userTag,
    );

    if (result.isLeft) {
      return Either.left(
        result.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }

    final data = result.right;
    if (data == null) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(SampleInviteCodeEntities(code: data.code));
  }
}
