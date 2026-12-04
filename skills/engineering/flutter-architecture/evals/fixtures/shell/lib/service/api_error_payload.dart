import 'package:dio/dio.dart';

/// What a failed call looked like on the wire. Error converters
/// ([IApiErrorConvertUsecase]) turn it into an error enum.
class ApiErrorPayload {
  const ApiErrorPayload({
    this.transport,
    this.statusCode,
    this.body,
    this.isParseError = false,
  });

  /// A 2xx response whose body could not be parsed into the expected DTO.
  const ApiErrorPayload.parse({this.statusCode, this.body})
    : transport = null,
      isParseError = true;

  /// Dio's failure kind; `null` for a parse error.
  final DioExceptionType? transport;

  /// HTTP status, when the server answered.
  final int? statusCode;

  /// Raw response body, when there was one.
  final Object? body;

  final bool isParseError;

  /// Server error code from a JSON body shaped `{"code": ..., "message": ...}`.
  String? get code => _field('code');

  /// Server error message from a JSON body shaped `{"code": ..., "message": ...}`.
  String? get message => _field('message');

  String? _field(String key) {
    final data = body;
    if (data is Map) {
      final value = data[key];
      if (value != null) return '$value';
    }
    return null;
  }
}
