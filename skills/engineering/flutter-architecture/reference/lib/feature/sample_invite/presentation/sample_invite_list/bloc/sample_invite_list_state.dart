import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

class SampleInviteListState {
  /// How loading the list went. Accepting or declining one invite never
  /// changes it: the list stays on screen, the View's Loading dialog shows
  /// the write's progress and its error dialog shows a failure.
  final LoadStatus loadStatus;
  final List<SampleInviteEntities> items;

  /// Why loading the list failed.
  final SampleInviteApiError? error;

  SampleInviteListState({
    this.loadStatus = LoadStatus.initial,
    this.items = const [],
    this.error,
  });

  bool get isEmpty => loadStatus == LoadStatus.succeed && items.isEmpty;

  SampleInviteListState copyWith({
    LoadStatus? loadStatus,
    List<SampleInviteEntities>? items,
    SampleInviteApiError? Function()? error,
  }) {
    return SampleInviteListState(
      loadStatus: loadStatus ?? this.loadStatus,
      items: items ?? this.items,
      error: error != null ? error() : this.error,
    );
  }
}
