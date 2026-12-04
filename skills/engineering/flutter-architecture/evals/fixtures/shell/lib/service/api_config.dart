import '../configurations.dart';

/// HTTP client configuration. Values are placeholders (R-SEC-1).
class ApiConfig {
  const ApiConfig({
    this.baseUrl = Configurations.apiBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
  });

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
}
