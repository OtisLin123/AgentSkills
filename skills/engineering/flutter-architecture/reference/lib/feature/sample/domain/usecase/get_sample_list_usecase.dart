import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class GetSampleListUsecase {
  final ISampleRepository sampleRepository;
  GetSampleListUsecase({required this.sampleRepository});

  /// `null` or an empty [keyword] lists every sample.
  Future<Either<ApiFailure<SampleApiError>, List<SampleEntities>>> call({
    String? keyword,
  }) async {
    final result = await sampleRepository.fetchSampleList(keyword: keyword);

    if (result.isLeft) {
      return Either.left(
        result.left ??
            ApiFailure.defaultFailure(unknownError: SampleApiError.unknown),
      );
    }

    final data = result.right ?? const [];
    return Either.right([
      for (final dto in data)
        SampleEntities(
          id: dto.id,
          title: dto.title,
          someType: SomeTypeEnum.fromStr(dto.someType),
        ),
    ]);
  }
}
