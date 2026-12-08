import 'package:flutter_example/service/domain/enum/api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';

class ApiErrorConvertUsecase implements IApiErrorConvertUsecase<ApiError> {
  @override
  ApiError get unknownError => ApiError.unknown;

  @override
  ApiError convertFromErrorCode(int? errorCode) {
    switch (errorCode) {
      case 1:
        return ApiError.ok;
      case 2:
        return ApiError.unauthorized;
      case 3:
        return ApiError.badRequest;
      case 99:
        return ApiError.unexpected;
      default:
        return ApiError.unknown;
    }
  }

  @override
  String message(ApiError error) {
    switch (error) {
      case ApiError.unauthorized:
        return 'server_error';
      case ApiError.badRequest:
        return 'server_error';
      case ApiError.unexpected:
        return 'server_error';
      case ApiError.unknown:
        return 'server_error';
      default:
        return '';
    }
  }
}
