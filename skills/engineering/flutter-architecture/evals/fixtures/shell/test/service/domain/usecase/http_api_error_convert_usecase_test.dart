import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/service/api_error_payload.dart';
import 'package:news_app/service/domain/enum/http_api_error.dart';
import 'package:news_app/service/domain/usecase/http_api_error_convert_usecase.dart';

void main() {
  const converter = HttpApiErrorConvertUsecase();

  HttpApiError status(int code) => converter.convert(
    ApiErrorPayload(transport: DioExceptionType.badResponse, statusCode: code),
  );

  test('maps status codes', () {
    expect(status(400), HttpApiError.badRequest);
    expect(status(401), HttpApiError.unauthorized);
    expect(status(403), HttpApiError.forbidden);
    expect(status(404), HttpApiError.notFound);
    expect(status(409), HttpApiError.conflict);
    expect(status(500), HttpApiError.server);
    expect(status(503), HttpApiError.server);
    expect(status(418), HttpApiError.unknown);
  });

  test('maps transport failures', () {
    HttpApiError transport(DioExceptionType type) =>
        converter.convert(ApiErrorPayload(transport: type));

    expect(transport(DioExceptionType.connectionTimeout), HttpApiError.timeout);
    expect(transport(DioExceptionType.receiveTimeout), HttpApiError.timeout);
    expect(transport(DioExceptionType.connectionError), HttpApiError.network);
    expect(transport(DioExceptionType.cancel), HttpApiError.cancelled);
  });

  test('maps a parse failure', () {
    expect(
      converter.convert(const ApiErrorPayload.parse(statusCode: 200)),
      HttpApiError.parse,
    );
  });
}
