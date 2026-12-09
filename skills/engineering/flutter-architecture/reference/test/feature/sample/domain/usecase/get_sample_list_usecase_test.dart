import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_list_usecase.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

void main() {
  test('Right: maps every DTO to an entity', () async {
    final usecase = GetSampleListUsecase(
      sampleRepository: FakeSampleRepository(),
    );

    final result = await usecase.call();

    expect(result.isRight, isTrue);
    final items = result.right ?? [];
    expect(items.map((e) => e.title), ['First', 'Second']);
    expect(items.last.someType, SomeTypeEnum.type2);
  });

  test(
    'Right: a type this app does not know becomes unknown, no throw',
    () async {
      final usecase = GetSampleListUsecase(
        sampleRepository: FakeSampleRepository(
          items: [SampleDto(id: '9', title: 'Newer', someType: 'TYPE9')],
        ),
      );

      final result = await usecase.call();

      expect(result.right?.single.someType, SomeTypeEnum.unknown);
    },
  );

  test('Right: passes the keyword to the repository', () async {
    final repository = FakeSampleRepository();
    final usecase = GetSampleListUsecase(sampleRepository: repository);

    final result = await usecase.call(keyword: 'sec');

    expect(repository.listKeywords, ['sec']);
    expect((result.right ?? []).map((e) => e.title), ['Second']);
  });

  test('Left: passes the API error through unchanged', () async {
    final repository = FakeSampleRepository()
      ..listError = SampleApiError.unauthorized;
    final usecase = GetSampleListUsecase(sampleRepository: repository);

    final result = await usecase.call();

    expect(result.isLeft, isTrue);
    expect(result.left?.error, SampleApiError.unauthorized);
  });
}
