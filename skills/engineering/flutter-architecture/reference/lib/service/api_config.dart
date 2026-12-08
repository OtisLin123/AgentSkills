import 'package:dio/dio.dart';
import 'package:flutter_example/configurations.dart';

class ApiConfig {
  BaseOptions options() {
    return BaseOptions(
      baseUrl: apiBaseUrl,
      contentType: Headers.jsonContentType,
    );
  }
}
