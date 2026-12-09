class SampleInviteEntities {
  final String id;

  /// The sample this invite is for.
  final String sampleId;
  final String title;

  /// Who sent the invite.
  final String fromName;

  SampleInviteEntities({
    required this.id,
    required this.sampleId,
    required this.title,
    required this.fromName,
  });
}
