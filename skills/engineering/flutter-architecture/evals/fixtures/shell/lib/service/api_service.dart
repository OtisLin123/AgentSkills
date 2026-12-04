import 'package:dio/dio.dart';
import 'package:flutter_either/flutter_either.dart';

import 'api_config.dart';
import 'api_error_payload.dart';
import 'api_failure.dart';
import 'api_result.dart';
import 'domain/enum/http_api_error.dart';
import 'domain/usecase/http_api_error_convert_usecase.dart';
import 'i_api_error_convert_usecase.dart';

/// Supplies the bearer token for requests. Placeholder: no auth yet.
typedef AuthTokenProvider = Future<String?> Function();

Future<String?> _noAuthToken() async => null;

/// The one HTTP client. Repositories call [get] / [post] with a parser for the
/// DTO and an error converter for their API's error enum.
class ApiService {
  ApiService({
    Dio? dio,
    ApiConfig config = const ApiConfig(),
    AuthTokenProvider authTokenProvider = _noAuthToken,
    this._httpErrorConverter = const HttpApiErrorConvertUsecase(),
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.sendTimeout,
      headers: {..._dio.options.headers, 'Accept': 'application/json'},
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Placeholder auth header; wire a real token source later.
          final token = await authTokenProvider();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final IApiErrorConvertUsecase<HttpApiError> _httpErrorConverter;

  Future<ApiResult<E, T>> get<E, T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
    required IApiErrorConvertUsecase<E> errorConverter,
  }) => _send(
    'GET',
    path,
    query: query,
    parse: parse,
    errorConverter: errorConverter,
  );

  Future<ApiResult<E, T>> post<E, T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
    required IApiErrorConvertUsecase<E> errorConverter,
  }) => _send(
    'POST',
    path,
    body: body,
    query: query,
    parse: parse,
    errorConverter: errorConverter,
  );

  Future<ApiResult<E, T>> _send<E, T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
    required IApiErrorConvertUsecase<E> errorConverter,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
    } on DioException catch (e, stackTrace) {
      return _failure(
        ApiErrorPayload(
          transport: e.type,
          statusCode: e.response?.statusCode,
          body: e.response?.data,
        ),
        errorConverter,
        stackTrace,
      );
    }

    try {
      return Either<ApiFailure<E>, T>.right(parse(response.data));
    } catch (_, stackTrace) {
      return _failure(
        ApiErrorPayload.parse(
          statusCode: response.statusCode,
          body: response.data,
        ),
        errorConverter,
        stackTrace,
      );
    }
  }

  ApiResult<E, T> _failure<E, T>(
    ApiErrorPayload payload,
    IApiErrorConvertUsecase<E> errorConverter,
    StackTrace stackTrace,
  ) => Either<ApiFailure<E>, T>.left(
    ApiFailure<E>(
      httpError: _httpErrorConverter.convert(payload),
      error: errorConverter.convert(payload),
      statusCode: payload.statusCode,
      message: payload.message,
      stackTrace: stackTrace,
    ),
  );
}
