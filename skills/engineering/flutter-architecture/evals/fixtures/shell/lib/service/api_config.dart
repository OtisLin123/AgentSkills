import 'package:dio/dio.dart';
import 'package:news_app/configurations.dart';

class ApiConfig {
  BaseOptions options() {
    return BaseOptions(
      baseUrl: apiBaseUrl,
      contentType: Headers.jsonContentType,
    );
  }
}
