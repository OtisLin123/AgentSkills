import 'api_error_payload.dart';

/// Converts a failed call into one error enum `E` (R-ERR-1).
///
/// Each API's converter lives at
/// `lib/service/domain/usecase/<name>_api_error_convert_usecase.dart`.
abstract interface class IApiErrorConvertUsecase<E> {
  E convert(ApiErrorPayload payload);
}
