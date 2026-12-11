/// Which of the Page's two modules shows.
enum SampleInviteCodePageMode { myCode, reader }

class SampleInviteCodePageState {
  /// My code first; the Page switches on the modules' buttons.
  final SampleInviteCodePageMode mode;

  SampleInviteCodePageState({this.mode = SampleInviteCodePageMode.myCode});

  SampleInviteCodePageState copyWith({SampleInviteCodePageMode? mode}) {
    return SampleInviteCodePageState(mode: mode ?? this.mode);
  }
}
