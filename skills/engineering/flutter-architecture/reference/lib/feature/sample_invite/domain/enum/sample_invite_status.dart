/// Where an invite stands, as the server sends it. A value this app version
/// does not know becomes [unknown] instead of throwing (R-UC-2).
enum SampleInviteStatus {
  /// Sent, not answered yet.
  pending(code: 'PENDING'),

  /// The user joined the sample.
  accepted(code: 'ACCEPTED'),

  unknown(code: '');

  final String code;
  const SampleInviteStatus({required this.code});

  factory SampleInviteStatus.fromStr(String statusStr) {
    switch (statusStr) {
      case 'PENDING':
        return SampleInviteStatus.pending;
      case 'ACCEPTED':
        return SampleInviteStatus.accepted;
      default:
        return SampleInviteStatus.unknown;
    }
  }
}
