import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/repository/domain/model/sample_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_code_parameter_dto.dart';
import 'package:flutter_example/repository/domain/model/sample_invite_dto.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class ISampleRepository {
  /// The samples whose title contains [keyword]; `null` or empty lists all.
  Future<Either<ApiFailure<SampleApiError>, List<SampleDto>>> fetchSampleList({
    String? keyword,
  });

  Future<Either<ApiFailure<SampleApiError>, SampleDto>> fetchSample(String id);

  Future<Either<ApiFailure<SampleApiError>, SampleDto>> updateSample({
    required String id,
    required String title,
  });

  /// The invites [userId] received to join a sample.
  Future<Either<ApiFailure<SampleApiError>, List<SampleInviteDto>>>
  fetchSampleInviteList({required String userId});

  /// Accepts or declines one invite. [manageType] is the wire value
  /// (`ACCEPT` / `DECLINE`). The API returns no data, so success is `void`.
  Future<Either<ApiFailure<SampleApiError>, void>> manageSampleInvite({
    required String userId,
    required String inviteId,
    required String manageType,
  });

  /// A new invite code for [userId], whose own tag is [userTag]. Each call
  /// makes a new code; an old one expires.
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeDto>>
  generateSampleInviteCode({required String userId, required String userTag});

  /// Whose invite code [code] is, asked by [userId]. Fails with
  /// `codeNotFound` or `codeExpired`.
  Future<Either<ApiFailure<SampleApiError>, SampleInviteCodeParameterDto>>
  fetchSampleInviteCodeParameter({
    required String userId,
    required String code,
  });

  /// The invite the user tagged [fromTag] sent [userId], with its status.
  /// Fails with `notFound` when they sent none.
  Future<Either<ApiFailure<SampleApiError>, SampleInviteDto>>
  fetchSampleInviteFrom({required String userId, required String fromTag});
}
