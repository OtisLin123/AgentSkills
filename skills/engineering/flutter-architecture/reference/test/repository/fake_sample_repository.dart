import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_parameter_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

/// Shared test double: answers Right from [items] and [invites], or Left when
/// a failure is set. [holdList], [holdUpdate], [holdInviteList],
/// [holdManageInvite], [holdCode] and [holdCodeParameter] keep a call in
/// flight until the test completes them. Each call keeps the gate it saw
/// when it started, so a test can hold several list calls on different gates
/// and finish them in any order.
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
              status: 'PENDING',
            ),
            SampleInviteDto(
              id: 'invite-2',
              sampleId: '2',
              title: 'Join Second',
              fromName: 'Bob',
              status: 'PENDING',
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
  SampleApiError? inviteListError;
  SampleApiError? manageInviteError;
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

  /// The code the next `generateSampleInviteCode` makes.
  String myCode = 'code-me';
  SampleApiError? codeError;
  Completer<void>? holdCode;

  /// `userId userTag` of every `generateSampleInviteCode`, in call order.
  final List<String> codeCalls = [];

  /// Whose each invite code is. `code-me` is the tests' own tag, `me`.
  final Map<String, String> codeTags = {
    'code-alice': 'alice',
    'code-bob': 'bob',
    'code-carol': 'carol',
    'code-me': 'me',
  };
  SampleApiError? codeParameterError;
  Completer<void>? holdCodeParameter;

  /// `userId code` of every `fetchSampleInviteCodeParameter`, in call order.
  final List<String> codeParameterCalls = [];

  /// Invites the user already accepted, by their sender's tag. A pending one
  /// is found in [invites] by its sender's name as tag.
  final Map<String, SampleInviteDto> acceptedInvites = {
    'carol': SampleInviteDto(
      id: 'invite-9',
      sampleId: '2',
      title: 'Join Second',
      fromName: 'Carol',
      status: 'ACCEPTED',
    ),
  };
  SampleApiError? inviteFromError;

  /// `userId fromTag` of every `fetchSampleInviteFrom`, in call order.
  final List<String> inviteFromCalls = [];

  ApiFailure<SampleApiError> _failure(SampleApiError error) =>
      ApiFailure.defaultFailure(unknownError: error);

  ApiFailure<SampleApiError> _inviteFailure(SampleApiError error) =>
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
  Future<Either<ApiFailure<SampleApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId}) async {
    inviteListUserIds.add(userId);
    final gate = holdInviteList;
    if (gate != null) await gate.future;
    final error = inviteListError;
    if (error != null) return Either.left(_inviteFailure(error));
    return Either.right(List.of(invites));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, void>> manageSampleInvite({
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
      return Either.left(_inviteFailure(SampleApiError.notFound));
    }
    invites.removeAt(index);
    return Either.right(null);
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeDto>>
  generateSampleInviteCode({
    required String userId,
    required String userTag,
  }) async {
    codeCalls.add('$userId $userTag');
    // The code this call makes, even if the test changes [myCode] meanwhile.
    final code = myCode;
    final gate = holdCode;
    if (gate != null) await gate.future;
    final error = codeError;
    if (error != null) return Either.left(_failure(error));
    return Either.right(SampleInviteCodeDto(code: code));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeParameterDto>>
  fetchSampleInviteCodeParameter({
    required String userId,
    required String code,
  }) async {
    codeParameterCalls.add('$userId $code');
    final gate = holdCodeParameter;
    if (gate != null) await gate.future;
    final error = codeParameterError;
    if (error != null) return Either.left(_failure(error));
    final tag = codeTags[code];
    if (tag == null) return Either.left(_failure(SampleApiError.codeNotFound));
    return Either.right(SampleInviteCodeParameterDto(fromTag: tag));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteDto>>
  fetchSampleInviteFrom({
    required String userId,
    required String fromTag,
  }) async {
    inviteFromCalls.add('$userId $fromTag');
    final error = inviteFromError;
    if (error != null) return Either.left(_failure(error));
    for (final invite in invites) {
      if (invite.fromName.toLowerCase() == fromTag) return Either.right(invite);
    }
    final accepted = acceptedInvites[fromTag];
    if (accepted != null) return Either.right(accepted);
    return Either.left(_failure(SampleApiError.notFound));
  }
}
