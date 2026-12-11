import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';

/// What the Sample Invite Code Page returns, on every way of leaving it: the
/// invite a code that was read resolved to, or nothing. It only reports what
/// happened; the Page that opened it decides what follows.
class SampleInviteCodePageResultData {
  /// A code resolved to this invite, with where it stands now.
  const SampleInviteCodePageResultData.read({
    required this.inviteId,
    required this.sampleId,
    required this.title,
    required this.fromName,
    required this.status,
  }) : isRead = true;

  /// Closed (X, back) without reading a code.
  const SampleInviteCodePageResultData.closed()
    : isRead = false,
      inviteId = '',
      sampleId = '',
      title = '',
      fromName = '',
      status = SampleInviteStatus.unknown;

  final bool isRead;
  final String inviteId;
  final String sampleId;
  final String title;
  final String fromName;
  final SampleInviteStatus status;
}
