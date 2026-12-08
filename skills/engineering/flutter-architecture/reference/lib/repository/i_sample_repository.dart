import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class ISampleRepository {
  Future<Either<ApiFailure<SampleApiError>, List<SampleDto>>> fetchSampleList();

  Future<Either<ApiFailure<SampleApiError>, SampleDto>> fetchSample(String id);

  Future<Either<ApiFailure<SampleApiError>, SampleDto>> updateSample({
    required String id,
    required String title,
  });
}
