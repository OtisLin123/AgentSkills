import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class GetSampleUsecase {
  final ISampleRepository sampleRepository;
  GetSampleUsecase({required this.sampleRepository});

  Future<Either<ApiFailure<SampleApiError>, SampleEntities>> call(
    String id,
  ) async {
    final result = await sampleRepository.fetchSample(id);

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
    return Either.right(
      SampleEntities(
        id: data.id,
        title: data.title,
        someType: SomeTypeEnum.fromStr(data.someType),
      ),
    );
  }
}
