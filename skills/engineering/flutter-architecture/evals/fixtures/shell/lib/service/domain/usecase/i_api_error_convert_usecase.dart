abstract class IApiErrorConvertUsecase<T> {
  T convertFromErrorCode(int? errorCode);

  String message(T error);

  T get unknownError;
}
