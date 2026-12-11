enum SampleApiError {
  ok,
  unauthorized,
  badRequest,
  notFound,

  /// No invite code has this value.
  codeNotFound,

  /// The invite code is too old: its owner has to show a new one.
  codeExpired,

  /// Not a server code: the code read is the user's own. The app finds this
  /// itself, between the two calls that resolve a code, and reports it the
  /// way it reports the server's errors (R-ERR-3).
  ownCode,
  unexpected,
  unknown,
}
