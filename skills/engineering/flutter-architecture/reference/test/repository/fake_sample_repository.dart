import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

/// Shared test double: answers Right from [items] and [invites], or Left when
/// a failure is set. [holdList], [holdUpdate], [holdInviteList] and
/// [holdManageInvite] keep a call in flight until the test completes them. Each call keeps the gate it saw when it started, so a test
/// can hold several list calls on different gates and finish them in any
/// order.
class FakeSampleRepository implements ISampleRepository {
  FakeSampleRepository({List<SampleDto>? items, List<SampleInviteDto>? invites})
    : items =
          items ??
          [
            SampleDto(id: '1', title: 'First', someType: 'TYPE1'),
            SampleDto(id: '2', title: 'Second', someType: 'TYPE2'),
          ],
      invites =
          invites ??
          [
            SampleInviteDto(
              id: 'invite-1',
              sampleId: '1',
              title: 'Join First',
              fromName: 'Alice',
            ),
            SampleInviteDto(
              id: 'invite-2',
              sampleId: '2',
              title: 'Join Second',
              fromName: 'Bob',
            ),
          ];

  final List<SampleDto> items;

  /// A successful accept or decline removes the invite, like the server.
  final List<SampleInviteDto> invites;

  SampleApiError? listError;
  SampleApiError? detailError;
  SampleApiError? updateError;
  Completer<void>? holdList;
  Completer<void>? holdUpdate;
  SampleInviteApiError? inviteListError;
  SampleInviteApiError? manageInviteError;
  Completer<void>? holdInviteList;
  Completer<void>? holdManageInvite;

  int listCalls = 0;

  /// The keyword of every `fetchSampleList`, in call order.
  final List<String?> listKeywords = [];

  /// Every `fetchSample`, from any screen: the detail module and the editor
  /// both fetch one item. To check that a step reloaded nothing, read the
  /// count just before that step and compare with it after.
  int detailCalls = 0;
  int updateCalls = 0;

  /// The userId of every `fetchSampleInviteList`, in call order.
  final List<String> inviteListUserIds = [];

  /// The userId of every `manageSampleInvite`, in call order.
  final List<String> manageInviteUserIds = [];

  /// The `inviteId:manageType` of every `manageSampleInvite`, in call order.
  final List<String> manageInviteCalls = [];

  ApiFailure<SampleApiError> _failure(SampleApiError error) =>
      ApiFailure.defaultFailure(unknownError: error);

  ApiFailure<SampleInviteApiError> _inviteFailure(SampleInviteApiError error) =>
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

  @override
  Future<Either<ApiFailure<SampleInviteApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId}) async {
    inviteListUserIds.add(userId);
    final gate = holdInviteList;
    if (gate != null) await gate.future;
    final error = inviteListError;
    if (error != null) return Either.left(_inviteFailure(error));
    return Either.right(List.of(invites));
  }

  @override
  Future<Either<ApiFailure<SampleInviteApiError>, void>> manageSampleInvite({
    required String userId,
    required String inviteId,
    required String manageType,
  }) async {
    manageInviteUserIds.add(userId);
    manageInviteCalls.add('$inviteId:$manageType');
    final gate = holdManageInvite;
    if (gate != null) await gate.future;
    final error = manageInviteError;
    if (error != null) return Either.left(_inviteFailure(error));
    final index = invites.indexWhere((invite) => invite.id == inviteId);
    if (index < 0) {
      return Either.left(_inviteFailure(SampleInviteApiError.notFound));
    }
    invites.removeAt(index);
    return Either.right(null);
  }
}
