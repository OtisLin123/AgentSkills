import 'package:dio/dio.dart';
import 'package:flutter_either/failure.dart';
import 'package:flutter_example/service/api_result.dart';
import 'package:flutter_example/service/domain/enum/api_http_error.dart';
import 'package:flutter_example/service/domain/usecase/api_error_convert_usecase.dart';
import 'package:flutter_example/service/domain/usecase/api_http_error_convert_usecase.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';

class ApiFailure<T> extends Failure<ApiHttpError, T> {
  ApiFailure({
    required super.error,
    required super.httpError,
    required super.stackTrace,
  });

  factory ApiFailure.fromDioException({
    required DioException error,
    IApiErrorConvertUsecase? converter,
  }) {
    ApiResult? result;
    if (error.response?.data is Map<String, dynamic>) {
      result = ApiResult.fromJson(error.response?.data);
    }
    IApiErrorConvertUsecase errorUsecase =
        converter ?? ApiErrorConvertUsecase();
    return ApiFailure(
      error: errorUsecase.convertFromErrorCode(result?.code),
      httpError: ApiHttpErrorConvertUsecase().convertFromDioException(error),
      stackTrace: error.stackTrace,
    );
  }

  factory ApiFailure.fromObject({
    required Object e,
    required StackTrace stackTrace,
    required T unknownError,
  }) {
    return ApiFailure(
      error: unknownError,
      httpError: ApiHttpError.unknown,
      stackTrace: stackTrace,
    );
  }

  factory ApiFailure.defaultFailure({required T unknownError}) {
    return ApiFailure(
      error: unknownError,
      httpError: ApiHttpError.unknown,
      stackTrace: StackTrace.current,
    );
  }
}
