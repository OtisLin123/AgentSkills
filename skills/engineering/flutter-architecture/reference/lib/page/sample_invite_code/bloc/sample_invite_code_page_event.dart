import 'sample_invite_code_page_state.dart';

abstract class SampleInviteCodePageEvent {}

/// Show [mode]: the user's own code or the reader.
class SampleInviteCodePageShowEvent extends SampleInviteCodePageEvent {
  final SampleInviteCodePageMode mode;

  SampleInviteCodePageShowEvent({required this.mode});
}
