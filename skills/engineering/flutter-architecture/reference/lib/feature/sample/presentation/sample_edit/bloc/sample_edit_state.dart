import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class SampleEditState {
  /// How loading the item went. Saving never changes it: the View's Loading
  /// dialog shows the save's progress and its error dialog shows a failure.
  final LoadStatus loadStatus;

  /// The item asked for, so Retry loads it again.
  final String? sampleId;

  /// The item as last loaded or saved; `null` until the first load succeeds.
  final SampleEntities? item;

  /// The title being edited.
  final String title;

  /// Why the first load failed.
  final SampleApiError? error;

  SampleEditState({
    this.loadStatus = LoadStatus.initial,
    this.sampleId,
    this.item,
    this.title = '',
    this.error,
  });

  SampleEditState copyWith({
    LoadStatus? loadStatus,
    String? Function()? sampleId,
    SampleEntities? Function()? item,
    String? title,
    SampleApiError? Function()? error,
  }) {
    return SampleEditState(
      loadStatus: loadStatus ?? this.loadStatus,
      sampleId: sampleId != null ? sampleId() : this.sampleId,
      item: item != null ? item() : this.item,
      title: title ?? this.title,
      error: error != null ? error() : this.error,
    );
  }
}
