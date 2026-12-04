import '../../app/app_dependencies.dart';

/// The work the splash waits for before leaving for the first tab.
typedef SplashStartup = Future<void> Function();

/// Constructs everything the Splash Page uses (R-COMP-2). Called once, from
/// `SplashPage`'s `State.initState`.
///
/// Today the startup is only a minimum display time. When real startup work
/// arrives (session restore, remote config), build its UseCases from [deps]
/// here and give the splash a Controller + BLoC (R-PAGE-3) so failures reach
/// the screen through state.
class SplashPageFactory {
  const SplashPageFactory(
    this.deps, {
    this.minimumDisplay = const Duration(seconds: 1),
  });

  final AppDependencies deps;
  final Duration minimumDisplay;

  SplashStartup create() =>
      () => Future<void>.delayed(minimumDisplay);
}
