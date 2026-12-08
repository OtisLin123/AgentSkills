import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';

/// Server error code → [SampleApiError] (used by ApiService), and
/// [SampleApiError] → i18n key (used by Controllers).
class SampleApiErrorConvertUsecase
    implements IApiErrorConvertUsecase<SampleApiError> {
  @override
  SampleApiError get unknownError => SampleApiError.unknown;

  @override
  SampleApiError convertFromErrorCode(int? errorCode) {
    switch (errorCode) {
      case 1:
        return SampleApiError.ok;
      case 2:
        return SampleApiError.unauthorized;
      case 3:
        return SampleApiError.badRequest;
      case 4:
        return SampleApiError.notFound;
      case 99:
        return SampleApiError.unexpected;
      default:
        return SampleApiError.unknown;
    }
  }

  @override
  String message(SampleApiError error) {
    switch (error) {
      case SampleApiError.notFound:
        return 'sample_not_found';
      case SampleApiError.unauthorized:
        return 'server_error';
      case SampleApiError.badRequest:
        return 'server_error';
      case SampleApiError.unexpected:
        return 'server_error';
      case SampleApiError.unknown:
        return 'server_error';
      default:
        return '';
    }
  }
}
