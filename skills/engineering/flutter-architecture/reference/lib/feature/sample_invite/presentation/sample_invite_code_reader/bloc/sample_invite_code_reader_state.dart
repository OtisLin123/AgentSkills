import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';

class SampleInviteCodeReaderState {
  /// How resolving the last code went: `inProgress` while it runs (a spinner
  /// in the scan frame). The module's own status, not a `loadStatus`: it loads
  /// nothing to show (R-STATE-2, R-BLOC-5).
  final LoadStatus resolveStatus;

  /// The invite the code resolved to; `null` until one did. Once set, the
  /// reader takes no more codes.
  final SampleInviteEntities? resolved;

  /// The last code that failed to resolve. The camera reads the code in
  /// front of it many times a second; this one is not tried again, so its
  /// error shows once. A code that is itself bad (unknown, expired, the
  /// user's own) stays rejected until another code fails; one that failed
  /// for another reason (a lost connection) is cleared after a few seconds,
  /// so holding it in front of the camera tries it again.
  final String? rejectedCode;

  SampleInviteCodeReaderState({
    this.resolveStatus = LoadStatus.initial,
    this.resolved,
    this.rejectedCode,
  });

  /// A code is being resolved.
  bool get isResolving => resolveStatus == LoadStatus.inProgress;

  /// Whether [code] is worth resolving: nothing is running, no code has
  /// resolved yet, and it is not the code that was just rejected.
  bool accepts(String code) =>
      !isResolving && resolved == null && code != rejectedCode;

  SampleInviteCodeReaderState copyWith({
    LoadStatus? resolveStatus,
    SampleInviteEntities? Function()? resolved,
    String? Function()? rejectedCode,
  }) {
    return SampleInviteCodeReaderState(
      resolveStatus: resolveStatus ?? this.resolveStatus,
      resolved: resolved != null ? resolved() : this.resolved,
      rejectedCode: rejectedCode != null ? rejectedCode() : this.rejectedCode,
    );
  }
}
