import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/entities/sample_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class SampleListState {
  final LoadStatus loadStatus;
  final List<SampleEntities> items;
  final SampleApiError? error;
  final String? selectedId;

  /// The keyword of the latest fetch; retry and reload repeat it.
  final String? keyword;

  /// Counts fetches, so a handler can tell whether a newer one started
  /// while it waited.
  final int requestId;

  SampleListState({
    this.loadStatus = LoadStatus.initial,
    this.items = const [],
    this.error,
    this.selectedId,
    this.keyword,
    this.requestId = 0,
  });

  bool get isEmpty => loadStatus == LoadStatus.succeed && items.isEmpty;

  SampleListState copyWith({
    LoadStatus? loadStatus,
    List<SampleEntities>? items,
    SampleApiError? Function()? error,
    String? Function()? selectedId,
    String? Function()? keyword,
    int? requestId,
  }) {
    return SampleListState(
      loadStatus: loadStatus ?? this.loadStatus,
      items: items ?? this.items,
      error: error != null ? error() : this.error,
      selectedId: selectedId != null ? selectedId() : this.selectedId,
      keyword: keyword != null ? keyword() : this.keyword,
      requestId: requestId ?? this.requestId,
    );
  }
}
