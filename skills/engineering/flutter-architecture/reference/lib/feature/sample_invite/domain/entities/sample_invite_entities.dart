import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';

class SampleInviteEntities {
  final String id;

  /// The sample this invite is for.
  final String sampleId;
  final String title;

  /// Who sent the invite.
  final String fromName;

  /// Whether it is still waiting for an answer. The list holds only pending
  /// invites; one read from its sender's code may be accepted already.
  final SampleInviteStatus status;

  SampleInviteEntities({
    required this.id,
    required this.sampleId,
    required this.title,
    required this.fromName,
    required this.status,
  });
}
