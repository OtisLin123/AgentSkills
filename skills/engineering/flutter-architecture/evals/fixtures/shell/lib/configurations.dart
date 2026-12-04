/// App-wide configuration values.
///
/// Values come from `--dart-define` with placeholder defaults. Never put live
/// secrets here (R-SEC-1). `USE_MOCK` is read only by `AppDependencies`
/// (R-COMP-1).
abstract final class Configurations {
  static const String appTitle = 'News';

  /// Placeholder; override with `--dart-define=API_BASE_URL=https://...`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );
}
