import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final converter = SampleApiErrorConvertUsecase();

  test('server codes become the invite code errors', () {
    expect(converter.convertFromErrorCode(5), SampleApiError.codeNotFound);
    expect(converter.convertFromErrorCode(6), SampleApiError.codeExpired);
  });

  test('ownCode has no server code: the app raises it itself', () {
    for (var code = 0; code < 100; code++) {
      expect(
        converter.convertFromErrorCode(code),
        isNot(SampleApiError.ownCode),
      );
    }
  });

  test('each invite code error has its own message', () {
    expect(
      converter.message(SampleApiError.codeNotFound),
      'sample_invite_code_not_found',
    );
    expect(
      converter.message(SampleApiError.codeExpired),
      'sample_invite_code_expired',
    );
    expect(converter.message(SampleApiError.ownCode), 'sample_invite_code_own');
  });
}
