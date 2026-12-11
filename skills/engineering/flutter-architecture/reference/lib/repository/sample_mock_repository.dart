import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_parameter_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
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

  /// Each invite points at one of [_items], so opening it finds the sample.
  final List<SampleInviteDto> _invites = [
    SampleInviteDto(
      id: 'invite-1',
      sampleId: '1',
      title: 'First sample',
      fromName: 'Alice',
      status: 'PENDING',
    ),
    SampleInviteDto(
      id: 'invite-2',
      sampleId: '2',
      title: 'Second sample',
      fromName: 'Bob',
      status: 'PENDING',
    ),
    SampleInviteDto(
      id: 'invite-3',
      sampleId: '3',
      title: 'Third sample',
      fromName: 'Carol',
      status: 'PENDING',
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
  Future<Either<ApiFailure<SampleApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId}) async {
    await Future.delayed(delay);
    return Either.right(List.of(_invites));
  }

  /// Accepting and declining both take the invite off the list. An accepted
  /// one is kept, so reading its sender's code still finds it.
  @override
  Future<Either<ApiFailure<SampleApiError>, void>> manageSampleInvite({
    required String userId,
    required String inviteId,
    required String manageType,
  }) async {
    await Future.delayed(delay);
    final index = _invites.indexWhere((invite) => invite.id == inviteId);
    if (index < 0) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.notFound),
      );
    }
    final invite = _invites.removeAt(index);
    if (manageType == 'ACCEPT') {
      _acceptedInvites[invite.fromName.toLowerCase()] = SampleInviteDto(
        id: invite.id,
        sampleId: invite.sampleId,
        title: invite.title,
        fromName: invite.fromName,
        status: 'ACCEPTED',
      );
    }
    return Either.right(null);
  }

  /// Fixed codes to type in a mock run, each standing for one case (any
  /// other code is `codeNotFound`):
  /// - [pendingCode]: Alice's, whose invite is pending (confirm, accept);
  /// - [acceptedCode]: Carol's, whose invite was accepted (the sample opens);
  /// - [expiredCode]: `codeExpired`.
  /// The code [generateSampleInviteCode] makes is the user's own (an error).
  static const pendingCode = 'code-alice';
  static const acceptedCode = 'code-carol';
  static const expiredCode = 'code-old';

  /// Whose each code is: the fixed ones, and every code made here.
  final Map<String, String> _codeTags = {
    pendingCode: 'alice',
    acceptedCode: 'carol',
  };
  int _madeCodes = 0;

  /// Invites the user already accepted, by their sender's tag.
  final Map<String, SampleInviteDto> _acceptedInvites = {
    'carol': SampleInviteDto(
      id: 'invite-9',
      sampleId: '2',
      title: 'Second sample',
      fromName: 'Carol',
      status: 'ACCEPTED',
    ),
  };

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeDto>>
  generateSampleInviteCode({
    required String userId,
    required String userTag,
  }) async {
    await Future.delayed(delay);
    final code = 'code-$userTag-${++_madeCodes}';
    _codeTags[code] = userTag;
    return Either.right(SampleInviteCodeDto(code: code));
  }

  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeParameterDto>>
  fetchSampleInviteCodeParameter({
    required String userId,
    required String code,
  }) async {
    await Future.delayed(delay);
    if (code == expiredCode) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.codeExpired),
      );
    }
    final tag = _codeTags[code];
    if (tag == null) {
      return Either.left(
        ApiFailure.defaultFailure(unknownError: SampleApiError.codeNotFound),
      );
    }
    return Either.right(SampleInviteCodeParameterDto(fromTag: tag));
  }

  /// A pending invite in the list, by its sender's name as tag, or one
  /// already accepted.
  @override
  Future<Either<ApiFailure<SampleApiError>, SampleInviteDto>>
  fetchSampleInviteFrom({
    required String userId,
    required String fromTag,
  }) async {
    await Future.delayed(delay);
    for (final invite in _invites) {
      if (invite.fromName.toLowerCase() == fromTag) return Either.right(invite);
    }
    final accepted = _acceptedInvites[fromTag];
    if (accepted != null) return Either.right(accepted);
    return Either.left(
      ApiFailure.defaultFailure(unknownError: SampleApiError.notFound),
    );
  }
}
