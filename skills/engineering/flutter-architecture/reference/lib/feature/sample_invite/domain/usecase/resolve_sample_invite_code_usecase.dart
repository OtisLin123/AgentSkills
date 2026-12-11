import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

/// One business operation over two APIs (R-UC-1): turn an invite code that
/// was read into the invite its owner sent. First whose code it is, then
/// their invite; the user's own code stops after the first call with
/// `ownCode`, an error the app raises itself (R-ERR-3).
class ResolveSampleInviteCodeUsecase {
  final ISampleRepository sampleRepository;
  ResolveSampleInviteCodeUsecase({required this.sampleRepository});

  /// The invite behind [code], read by [userId], whose own tag is [userTag].
  Future<Either<ApiFailure<SampleApiError>, SampleInviteEntities>> call({
    required String userId,
    required String userTag,
    required String code,
  }) async {
    final parameter = await sampleRepository.fetchSampleInviteCodeParameter(
      userId: userId,
      code: code,
    );
    if (parameter.isLeft) {
      return Either.left(
        parameter.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    final fromTag = parameter.right?.fromTag;
    if (fromTag == null) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    if (fromTag == userTag) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.ownCode),
      );
    }

    final invite = await sampleRepository.fetchSampleInviteFrom(
      userId: userId,
      fromTag: fromTag,
    );
    if (invite.isLeft) {
      return Either.left(
        invite.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    final data = invite.right;
    if (data == null) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(
      SampleInviteEntities(
        id: data.id,
        sampleId: data.sampleId,
        title: data.title,
        fromName: data.fromName,
        status: SampleInviteStatus.fromStr(data.status),
      ),
    );
  }
}
