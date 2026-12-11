import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/repository/sample_mock_repository.dart';
import 'package:flutter_example/repository/sample_repository.dart';

/// The only place that picks repository implementations.
/// `flutter run --dart-define=USE_MOCK=true` runs on mock data.
class AppDependencies {
  AppDependencies({required this.sampleRepository});

  /// `--dart-define=USE_MOCK=true`: run on mock data.
  static const useMock = bool.fromEnvironment('USE_MOCK');

  /// A mock run has no sign-in; the app starts with this tag, so the user's
  /// invite code has a tag to send.
  static const mockUserTag = 'sample-user';

  factory AppDependencies.fromEnvironment() {
    return AppDependencies(
      sampleRepository: useMock ? SampleMockRepository() : SampleRepository(),
    );
  }

  final ISampleRepository sampleRepository;
}
