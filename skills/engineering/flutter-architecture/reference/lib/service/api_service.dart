import 'package:dio/dio.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/helper/app_helper.dart';
import 'package:flutter_example/service/api_config.dart';
import 'package:flutter_example/service/api_failure.dart';
import 'package:flutter_example/service/api_result.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';

class ApiService {
  static final Dio _dio = Dio(ApiConfig().options())
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          /// Need check with user what is X-Auth.
          options.headers['X-Auth'] = 'need check with user';
          return handler.next(options);
        },
      ),
    )
    ..interceptors.add(
      LogInterceptor(
        requestHeader: true,
        requestBody: !AppHelper().isPrd(),
        responseBody: !AppHelper().isPrd(),
      ),
    );

  Future<Either<ApiFailure<ApiErrorType>, ApiResult>> post<ApiErrorType>({
    required String method,
    required Map<String, dynamic> body,
    CancelToken? cancelToken,
    required IApiErrorConvertUsecase<ApiErrorType> converter,
  }) async {
    return execute(
      run: (dio) async {
        return await dio.post(method, data: body, cancelToken: cancelToken);
      },
      converter: converter,
    );
  }

  Future<Either<ApiFailure<ApiErrorType>, ApiResult>> get<ApiErrorType>({
    required String method,
    CancelToken? cancelToken,
    required IApiErrorConvertUsecase<ApiErrorType> converter,
  }) async {
    return execute(
      run: (dio) async {
        return await dio.get(method, cancelToken: cancelToken);
      },
      converter: converter,
    );
  }

  Future<Either<ApiFailure<T>, ApiResult>> execute<T>({
    required Future<Response> Function(Dio dio) run,
    required IApiErrorConvertUsecase<T> converter,
  }) async {
    try {
      Response response = await run.call(_dio);
      return Either.right(ApiResult.fromJson(response.data));
    } on DioException catch (e) {
      return Either.left(
        ApiFailure.fromDioException(error: e, converter: converter),
      );
    } catch (e, stackTrace) {
      return Either.left(
        ApiFailure.fromObject(
          e: e,
          stackTrace: stackTrace,
          unknownError: converter.unknownError,
        ),
      );
    }
  }
}
