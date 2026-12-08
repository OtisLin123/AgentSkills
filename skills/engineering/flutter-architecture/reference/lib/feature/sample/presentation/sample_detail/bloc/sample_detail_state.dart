import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class SampleDetailState {
  final LoadStatus loadStatus;

  /// The item asked for; `null` shows the placeholder.
  final String? sampleId;

  /// The loaded item, kept while the same id reloads.
  final SampleEntities? item;
  final SampleApiError? error;

  SampleDetailState({
    this.loadStatus = LoadStatus.initial,
    this.sampleId,
    this.item,
    this.error,
  });

  bool get hasSelection => sampleId != null;

  SampleDetailState copyWith({
    LoadStatus? loadStatus,
    String? Function()? sampleId,
    SampleEntities? Function()? item,
    SampleApiError? Function()? error,
  }) {
    return SampleDetailState(
      loadStatus: loadStatus ?? this.loadStatus,
      sampleId: sampleId != null ? sampleId() : this.sampleId,
      item: item != null ? item() : this.item,
      error: error != null ? error() : this.error,
    );
  }
}
