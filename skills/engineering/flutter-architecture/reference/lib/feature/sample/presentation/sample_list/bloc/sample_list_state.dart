import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class SampleListState {
  final LoadStatus loadStatus;
  final List<SampleEntities> items;
  final SampleApiError? error;
  final String? selectedId;

  SampleListState({
    this.loadStatus = LoadStatus.initial,
    this.items = const [],
    this.error,
    this.selectedId,
  });

  bool get isEmpty => loadStatus == LoadStatus.succeed && items.isEmpty;

  SampleListState copyWith({
    LoadStatus? loadStatus,
    List<SampleEntities>? items,
    SampleApiError? Function()? error,
    String? Function()? selectedId,
  }) {
    return SampleListState(
      loadStatus: loadStatus ?? this.loadStatus,
      items: items ?? this.items,
      error: error != null ? error() : this.error,
      selectedId: selectedId != null ? selectedId() : this.selectedId,
    );
  }
}
