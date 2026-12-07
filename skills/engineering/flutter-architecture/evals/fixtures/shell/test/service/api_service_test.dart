import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/service/api_config.dart';
import 'package:news_app/service/api_error_payload.dart';
import 'package:news_app/service/api_service.dart';
import 'package:news_app/service/domain/enum/http_api_error.dart';
import 'package:news_app/service/i_api_error_convert_usecase.dart';

enum _TestApiError { notFound, unknown }

class _TestApiErrorConverter implements IApiErrorConvertUsecase<_TestApiError> {
  const _TestApiErrorConverter();

  @override
  _TestApiError convert(ApiErrorPayload payload) => payload.code == 'NOT_FOUND'
      ? _TestApiError.notFound
      : _TestApiError.unknown;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, this.body);

  final int statusCode;
  final Object body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const converter = _TestApiErrorConverter();

  ApiService serviceWith(_FakeAdapter adapter, {String? token}) => ApiService(
    dio: Dio()..httpClientAdapter = adapter,
    config: const ApiConfig(baseUrl: 'https://api.test'),
    authTokenProvider: () async => token,
  );

  String parseName(Object? data) =>
      (data as Map<String, dynamic>)['name'] as String;

  test('get returns Right with the parsed value', () async {
    final adapter = _FakeAdapter(200, {'name': 'hello'});

    final result = await serviceWith(adapter)
        .get('/items/1', parse: parseName, errorConverter: converter);

    expect(result.isRight, isTrue);
    expect(result.right, 'hello');
    expect(adapter.lastRequest?.uri.toString(), 'https://api.test/items/1');
    expect(adapter.lastRequest?.headers['Authorization'], isNull);
  });

  test('post sends the body and the placeholder auth header', () async {
    final adapter = _FakeAdapter(200, {'name': 'created'});

    final result = await serviceWith(adapter, token: 'test-token').post(
      '/items',
      body: {'name': 'created'},
      parse: parseName,
      errorConverter: converter,
    );

    expect(result.isRight, isTrue);
    expect(adapter.lastRequest?.method, 'POST');
    expect(adapter.lastRequest?.headers['Authorization'], 'Bearer test-token');
  });

  test('an error status returns Left with both converters applied', () async {
    final adapter = _FakeAdapter(404, {
      'code': 'NOT_FOUND',
      'message': 'missing',
    });

    final result = await serviceWith(adapter)
        .get('/items/2', parse: parseName, errorConverter: converter);

    expect(result.isLeft, isTrue);
    final failure = result.left;
    expect(failure?.httpError, HttpApiError.notFound);
    expect(failure?.error, _TestApiError.notFound);
    expect(failure?.statusCode, 404);
    expect(failure?.message, 'missing');
  });

  test('an unparseable body returns Left with a parse error', () async {
    final adapter = _FakeAdapter(200, {'unexpected': true});

    final result = await serviceWith(adapter)
        .get('/items/3', parse: parseName, errorConverter: converter);

    expect(result.isLeft, isTrue);
    expect(result.left?.httpError, HttpApiError.parse);
    expect(result.left?.error, _TestApiError.unknown);
  });
}
