/// Transport-level error of any HTTP call.
enum HttpApiError {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  server,
  timeout,
  network,
  cancelled,
  parse,
  unknown,
}
