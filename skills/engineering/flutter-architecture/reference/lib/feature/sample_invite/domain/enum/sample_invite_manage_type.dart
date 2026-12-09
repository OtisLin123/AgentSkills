/// What to do with an invite: one manage API serves both actions.
///
/// Request-only: the app sends [code] and never reads it back, so there is no
/// `fromStr`. An enum the app parses from a response has one
/// (`SomeTypeEnum.fromStr`).
enum SampleInviteManageType {
  accept(code: 'ACCEPT'),
  decline(code: 'DECLINE');

  final String code;
  const SampleInviteManageType({required this.code});
}
