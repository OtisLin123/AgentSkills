import 'package:dio/dio.dart';
import 'package:flutter_example/service/domain/enum/api_http_error.dart';

class ApiHttpErrorConvertUsecase {
  ApiHttpError convertFromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiHttpError.connectionTimeout;
      case DioExceptionType.sendTimeout:
        return ApiHttpError.sendTimeout;
      case DioExceptionType.receiveTimeout:
        return ApiHttpError.receiveTimeout;
      case DioExceptionType.badCertificate:
        return ApiHttpError.badCertificate;
      case DioExceptionType.badResponse:
        return ApiHttpError.badResponse;
      case DioExceptionType.cancel:
        return ApiHttpError.cancel;
      case DioExceptionType.connectionError:
        return ApiHttpError.connectionError;
      case DioExceptionType.unknown:
        return ApiHttpError.unknown;
      case DioExceptionType.transformTimeout:
        return ApiHttpError.transformTimeout;
    }
  }
}
