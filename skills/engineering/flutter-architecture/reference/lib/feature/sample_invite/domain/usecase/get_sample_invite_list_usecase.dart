import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

class GetSampleInviteListUsecase {
  final ISampleRepository sampleRepository;
  GetSampleInviteListUsecase({required this.sampleRepository});

  /// The invites [userId] received.
  Future<Either<ApiFailure<SampleInviteApiError>, List<SampleInviteEntities>>>
  call({required String userId}) async {
    final result = await sampleRepository.fetchSampleInviteList(userId: userId);

    if (result.isLeft) {
      return Either.left(
        result.left ??
            ApiFailure.defaultFailure(
              unknownError: SampleInviteApiError.unknown,
            ),
      );
    }

    final data = result.right ?? const [];
    return Either.right([
      for (final dto in data)
        SampleInviteEntities(
          id: dto.id,
          sampleId: dto.sampleId,
          title: dto.title,
          fromName: dto.fromName,
        ),
    ]);
  }
}
