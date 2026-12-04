import 'domain/enum/http_api_error.dart';

/// A failed API call: the transport-level [httpError] plus the API's own
/// error enum [error]. Passes through UseCases unchanged (R-UC-3).
class ApiFailure<E> {
  const ApiFailure({
    required this.httpError,
    required this.error,
    this.statusCode,
    this.message,
    this.stackTrace,
  });

  final HttpApiError httpError;
  final E error;
  final int? statusCode;
  final String? message;
  final StackTrace? stackTrace;

  @override
  String toString() =>
      'ApiFailure(httpError: $httpError, error: $error, statusCode: $statusCode, message: $message)';
}
