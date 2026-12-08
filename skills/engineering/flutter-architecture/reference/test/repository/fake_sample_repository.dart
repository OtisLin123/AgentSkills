import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

/// Shared test double: answers Right from [items], or Left when a failure is
/// set. [holdList] and [holdUpdate] keep a call in flight until the test
/// completes them. Each call keeps the gate it saw when it started, so a test
/// can hold several list calls on different gates and finish them in any
/// order.
class FakeSampleRepository implements ISampleRepository {
  FakeSampleRepository({List<SampleDto>? items})
    : items =
          items ??
          [
            SampleDto(id: '1', title: 'First', someType: 'TYPE1'),
            SampleDto(id: '2', title: 'Second', someType: 'TYPE2'),
          ];

  final List<SampleDto> items;

  SampleApiError? listError;
  SampleApiError? detailError;
  SampleApiError? updateError;
  Completer<void>? holdList;
  Completer<void>? holdUpdate;

  int listCalls = 0;

  /// The keyword of every `fetchSampleList`, in call order.
  final List<String?> listKeywords = [];

  /// Every `fetchSample`, from any screen: the detail module and the editor
  /// both fetch one item. To check that a step reloaded nothing, read the
  /// count just before that step and compare with it after.
  int detailCalls = 0;
  int updateCalls = 0;

  ApiFailure<SampleApiError> _failure(SampleApiError error) =>
      ApiFailure.defaultFailure(unknownError: error);

  @override
  Future<Either<ApiFailure<SampleApiError>, List<SampleDto>>> fetchSampleList({
    String? keyword,
  }) async {
    listCalls++;
    listKeywords.add(keyword);
    final gate = holdList;
    if (gate != null) await gate.future;
    final error = listError;
    if (error != null) return Either.left(_failure(error));
    // An empty query is contained in every title, so it lists all.
    final query = (keyword ?? '').toLowerCase();
    return Either.right([
      for (final item in items)
        if (item.title.toLowerCase().contains(query)) item,
    ]);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> fetchSample(
    String id,
  ) async {
    detailCalls++;
    final error = detailError;
    if (error != null) return Either.left(_failure(error));
    for (final item in items) {
      if (item.id == id) return Either.right(item);
    }
    return Either.left(_failure(SampleApiError.notFound));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleDto>> updateSample({
    required String id,
    required String title,
  }) async {
    updateCalls++;
    final gate = holdUpdate;
    if (gate != null) await gate.future;
    final error = updateError;
    if (error != null) return Either.left(_failure(error));
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return Either.left(_failure(SampleApiError.notFound));
    items[index] = items[index].copyWith(title: title);
    return Either.right(items[index]);
  }
}
