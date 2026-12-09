import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';

/// Server error code → [SampleInviteApiError] (used by ApiService), and
/// [SampleInviteApiError] → i18n key (used by Controllers).
class SampleInviteApiErrorConvertUsecase
    implements IApiErrorConvertUsecase<SampleInviteApiError> {
  @override
  SampleInviteApiError get unknownError => SampleInviteApiError.unknown;

  @override
  SampleInviteApiError convertFromErrorCode(int? errorCode) {
    switch (errorCode) {
      case 1:
        return SampleInviteApiError.ok;
      case 2:
        return SampleInviteApiError.unauthorized;
      case 3:
        return SampleInviteApiError.badRequest;
      case 4:
        return SampleInviteApiError.notFound;
      case 99:
        return SampleInviteApiError.unexpected;
      default:
        return SampleInviteApiError.unknown;
    }
  }

  @override
  String message(SampleInviteApiError error) {
    switch (error) {
      case SampleInviteApiError.notFound:
        return 'sample_invite_not_found';
      case SampleInviteApiError.unauthorized:
        return 'server_error';
      case SampleInviteApiError.badRequest:
        return 'server_error';
      case SampleInviteApiError.unexpected:
        return 'server_error';
      case SampleInviteApiError.unknown:
        return 'server_error';
      default:
        return '';
    }
  }
}
