import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_code_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

class SampleInviteMyCodeState {
  /// How making the code went.
  final LoadStatus loadStatus;

  /// The code on screen, kept while a new one is made (R-VIEW-6).
  final SampleInviteCodeEntities? code;

  /// Why making the code failed.
  final SampleApiError? error;

  /// Counts requests, so only the newest one writes its answer (R-BLOC-3).
  final int requestId;

  SampleInviteMyCodeState({
    this.loadStatus = LoadStatus.initial,
    this.code,
    this.error,
    this.requestId = 0,
  });

  SampleInviteMyCodeState copyWith({
    LoadStatus? loadStatus,
    SampleInviteCodeEntities? Function()? code,
    SampleApiError? Function()? error,
    int? requestId,
  }) {
    return SampleInviteMyCodeState(
      loadStatus: loadStatus ?? this.loadStatus,
      code: code != null ? code() : this.code,
      error: error != null ? error() : this.error,
      requestId: requestId ?? this.requestId,
    );
  }
}
