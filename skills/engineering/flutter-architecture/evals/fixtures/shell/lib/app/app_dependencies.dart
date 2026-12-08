/// The only place that picks repository implementations.
/// `flutter run --dart-define=USE_MOCK=true` runs on mock data.
/// `/flutter-repository` adds each repository here as its interface.
class AppDependencies {
  AppDependencies();

  factory AppDependencies.fromEnvironment() {
    return AppDependencies();
  }
}
