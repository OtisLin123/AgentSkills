class ApiResult {
  final String result;
  final int? code;
  final dynamic data;

  ApiResult({required this.result, required this.code, required this.data});

  factory ApiResult.fromJson(Map<String, dynamic>? json) {
    return ApiResult(
      result: json?['result'] ?? "",
      code: json?['code'],
      data: json?['data'],
    );
  }
}
