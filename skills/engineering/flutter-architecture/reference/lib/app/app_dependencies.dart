import 'package:flutter_example/repository/i_sample_repository.dart';
import 'package:flutter_example/repository/sample_mock_repository.dart';
import 'package:flutter_example/repository/sample_repository.dart';

/// The only place that picks repository implementations.
/// `flutter run --dart-define=USE_MOCK=true` runs on mock data.
class AppDependencies {
  AppDependencies({required this.sampleRepository});

  factory AppDependencies.fromEnvironment() {
    const useMock = bool.fromEnvironment('USE_MOCK');
    return AppDependencies(
      sampleRepository: useMock ? SampleMockRepository() : SampleRepository(),
    );
  }

  final ISampleRepository sampleRepository;
}
