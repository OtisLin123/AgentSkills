import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

/// Offline data for `--dart-define=USE_MOCK=true`. Tests use a fake instead.
class SampleMockRepository implements ISampleRepository {
  SampleMockRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  final List<SampleDto> _items = [
    SampleDto(id: '1', title: 'First sample', someType: 'TYPE1'),
    SampleDto(id: '2', title: 'Second sample', someType: 'TYPE2'),
    SampleDto(id: '3', title: 'Third sample', someType: 'TYPE1'),
  ];

  @override
  Future<Either<ApiFailure<SampleApiError>, List<SampleDto>>> fetchSampleList({
    String? keyword,
  }) async {
    await Future.delayed(delay);
    // An empty query is contained in every title, so it lists all.
    final query = (keyword ?? '').toLowerCase();
    return Either.right([
      for (final item in _items)
        if (item.title.toLowerCase().contains(query)) item,
    ]);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> fetchSample(
    String id,
  ) async {
    await Future.delayed(delay);
    for (final item in _items) {
      if (item.id == id) return Either.right(item);
    }
    return Either.left(
      ApiFailure.defaultFailure(unknownError: SampleApiError.notFound),
    );
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> updateSample({
    required String id,
    required String title,
  }) async {
    await Future.delayed(delay);
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.notFound),
      );
    }
    _items[index] = _items[index].copyWith(title: title);
    return Either.right(_items[index]);
  }
}
