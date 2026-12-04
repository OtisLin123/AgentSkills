/// The one place that chooses repository implementations (R-COMP-1).
///
/// No repositories yet. Each feature adds a field for its repository
/// **interface** (e.g. `final INewsRepository newsRepository;`) and fills it in
/// [AppDependencies.mock] with the mock and in [AppDependencies.remote] with the
/// remote implementation. Page factories receive this object (R-COMP-2).
class AppDependencies {
  const AppDependencies();

  /// Mock repositories, for offline/demo runs (`--dart-define=USE_MOCK=true`).
  factory AppDependencies.mock() => const AppDependencies();

  /// Remote repositories backed by `ApiService`.
  factory AppDependencies.remote() => const AppDependencies();

  /// Chooses [AppDependencies.mock] or [AppDependencies.remote] from
  /// `--dart-define=USE_MOCK`. Nothing else in the app reads `USE_MOCK`.
  factory AppDependencies.fromEnvironment() {
    const useMock = bool.fromEnvironment('USE_MOCK');
    return useMock ? AppDependencies.mock() : AppDependencies.remote();
  }
}
