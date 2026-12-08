import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: maps the DTO to an entity', () async {
    final usecase = GetSampleUsecase(sampleRepository: FakeSampleRepository());

    final result = await usecase.call('2');

    expect(result.right?.title, 'Second');
  });

  test('Left: passes notFound through unchanged', () async {
    final usecase = GetSampleUsecase(sampleRepository: FakeSampleRepository());

    final result = await usecase.call('missing');

    expect(result.left?.error, SampleApiError.notFound);
  });
}
