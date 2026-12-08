import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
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
}
