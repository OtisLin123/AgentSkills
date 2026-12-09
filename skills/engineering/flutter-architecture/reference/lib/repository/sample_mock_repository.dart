import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

/// Offline data for `--dart-define=USE_MOCK=true`. Tests use a fake instead.
class SampleMockRepository implements ISampleRepository {
  SampleMockRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  final List<SampleDto> _items = [
    SampleDto(id: '1', title: 'First sample', someType: 'TYPE1'),
    SampleDto(id: '2', title: 'Second sample', someType: 'TYPE2'),
    SampleDto(id: '3', title: 'Third sample', someType: 'TYPE1'),
  ];

  /// Each invite points at one of [_items], so opening it finds the sample.
  final List<SampleInviteDto> _invites = [
    SampleInviteDto(
      id: 'invite-1',
      sampleId: '1',
      title: 'First sample',
      fromName: 'Alice',
    ),
    SampleInviteDto(
      id: 'invite-2',
      sampleId: '2',
      title: 'Second sample',
      fromName: 'Bob',
    ),
    SampleInviteDto(
      id: 'invite-3',
      sampleId: '3',
      title: 'Third sample',
      fromName: 'Carol',
    ),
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

  /// Every user gets the same invites: the mock has no sign-in.
  @override
  Future<Either<ApiFailure<SampleInviteApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId}) async {
    await Future.delayed(delay);
    return Either.right(List.of(_invites));
  }

  /// Accepting and declining both take the invite off the list.
  @override
  Future<Either<ApiFailure<SampleInviteApiError>, void>> manageSampleInvite({
    required String userId,
    required String inviteId,
    required String manageType,
  }) async {
    await Future.delayed(delay);
    final index = _invites.indexWhere((invite) => invite.id == inviteId);
    if (index < 0) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleInviteApiError.notFound),
      );
    }
    _invites.removeAt(index);
    return Either.right(null);
  }
}
