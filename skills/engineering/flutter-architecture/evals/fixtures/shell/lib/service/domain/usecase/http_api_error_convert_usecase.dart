import 'package:dio/dio.dart';

import '../../api_error_payload.dart';
import '../../i_api_error_convert_usecase.dart';
import '../enum/http_api_error.dart';

/// Maps any failed call to [HttpApiError]. `ApiService` runs it on every
/// failure; API-specific converters run alongside it.
class HttpApiErrorConvertUsecase
    implements IApiErrorConvertUsecase<HttpApiError> {
  const HttpApiErrorConvertUsecase();

  @override
  HttpApiError convert(ApiErrorPayload payload) {
    if (payload.isParseError) return HttpApiError.parse;

    switch (payload.transport) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return HttpApiError.timeout;
      case DioExceptionType.connectionError:
        return HttpApiError.network;
      case DioExceptionType.cancel:
        return HttpApiError.cancelled;
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case null:
        break;
    }

    final status = payload.statusCode;
    if (status == null) {
      return payload.transport == DioExceptionType.unknown
          ? HttpApiError.network
          : HttpApiError.unknown;
    }
    if (status == 400) return HttpApiError.badRequest;
    if (status == 401) return HttpApiError.unauthorized;
    if (status == 403) return HttpApiError.forbidden;
    if (status == 404) return HttpApiError.notFound;
    if (status == 409) return HttpApiError.conflict;
    if (status >= 500) return HttpApiError.server;
    return HttpApiError.unknown;
  }
}
