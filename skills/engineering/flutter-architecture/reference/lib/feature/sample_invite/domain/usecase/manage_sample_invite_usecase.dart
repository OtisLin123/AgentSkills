import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_manage_type.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

/// One API serves accept and decline, so one UseCase takes the action as
/// [SampleInviteManageType]. The Controller still has one method per action.
class ManageSampleInviteUsecase {
  final ISampleRepository sampleRepository;
  ManageSampleInviteUsecase({required this.sampleRepository});

  /// The API returns no data, so success is `void`: `Either.right(null)`.
  Future<Either<ApiFailure<SampleInviteApiError>, void>> call({
    required String userId,
    required String inviteId,
    required SampleInviteManageType manageType,
  }) async {
    final result = await sampleRepository.manageSampleInvite(
      userId: userId,
      inviteId: inviteId,
      manageType: manageType.code,
    );

    if (result.isLeft) {
      return Either.left(
        result.left ??
            ApiFailure.defaultFailure(
              unknownError: SampleInviteApiError.unknown,
            ),
      );
    }
    return Either.right(null);
  }
}
