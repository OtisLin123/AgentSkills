import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_parameter_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/api_result.dart';
import 'package:flutter_example/service/api_service.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';

class SampleRepository implements ISampleRepository {
  @override
  Future<Either<ApiFailure<SampleApiError>, List<SampleDto>>> fetchSampleList({
    String? keyword,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample',
          body: {'keyword': keyword},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    final data = response.right?.data;
    final list = data is List ? data : const [];
    return Either.right([
      for (final item in list)
        if (item is Map<String, dynamic>) SampleDto.fromJson(item),
    ]);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> fetchSample(
    String id,
  ) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/detail',
          body: {'id': id},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(SampleDto.fromJson(response.right?.data ?? {}));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> updateSample({
    required String id,
    required String title,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/update',
          body: {'id': id, 'title': title},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(SampleDto.fromJson(response.right?.data ?? {}));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId}) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/invite',
          body: {'userId': userId},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    final data = response.right?.data;
    final list = data is List ? data : const [];
    return Either.right([
      for (final item in list)
        if (item is Map<String, dynamic>) SampleInviteDto.fromJson(item),
    ]);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, void>> manageSampleInvite({
    required String userId,
    required String inviteId,
    required String manageType,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/invite/manage',
          body: {
            'userId': userId,
            'inviteId': inviteId,
            'manageType': manageType,
          },
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(null);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeDto>>
  generateSampleInviteCode({
    required String userId,
    required String userTag,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/invite/code',
          body: {'userId': userId, 'userTag': userTag},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(
      SampleInviteCodeDto.fromJson(response.right?.data ?? {}),
    );
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeParameterDto>>
  fetchSampleInviteCodeParameter({
    required String userId,
    required String code,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/invite/code/parameter',
          body: {'userId': userId, 'code': code},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(
      SampleInviteCodeParameterDto.fromJson(response.right?.data ?? {}),
    );
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteDto>>
  fetchSampleInviteFrom({
    required String userId,
    required String fromTag,
  }) async {
    Either<ApiFailure<SampleApiError>, ApiResult> response = await ApiService()
        .post<SampleApiError>(
          method: '/api/sample/invite/from',
          body: {'userId': userId, 'fromTag': fromTag},
          converter: SampleApiErrorConvertUsecase(),
        );
    if (response.isLeft) {
      return Either.left(
        response.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }
    return Either.right(SampleInviteDto.fromJson(response.right?.data ?? {}));
  }
}
