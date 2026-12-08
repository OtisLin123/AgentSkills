import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: returns the saved entity', () async {
    final usecase = UpdateSampleUsecase(
      sampleRepository: FakeSampleRepository(),
    );

    final result = await usecase.call(id: '1', title: 'Renamed');

    expect(result.right?.title, 'Renamed');
  });

  test('Left: passes the API error through unchanged', () async {
    final repository = FakeSampleRepository()
      ..updateError = SampleApiError.badRequest;
    final usecase = UpdateSampleUsecase(sampleRepository: repository);

    final result = await usecase.call(id: '1', title: 'Renamed');

    expect(result.left?.error, SampleApiError.badRequest);
  });
}
