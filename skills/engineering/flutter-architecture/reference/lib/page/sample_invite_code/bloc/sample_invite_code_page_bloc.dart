import 'package:flutter_bloc/flutter_bloc.dart';
import 'sample_invite_code_page_event.dart';
import 'sample_invite_code_page_state.dart';

class SampleInviteCodePageBloc
    extends Bloc<SampleInviteCodePageEvent, SampleInviteCodePageState> {
  SampleInviteCodePageBloc({SampleInviteCodePageState? initialState})
    : super(initialState ?? SampleInviteCodePageState()) {
    on<SampleInviteCodePageShowEvent>(_onSampleInviteCodePageShowEvent);
  }

  Future<void> _onSampleInviteCodePageShowEvent(
    SampleInviteCodePageShowEvent event,
    Emitter<SampleInviteCodePageState> emit,
  ) async {
    emit(state.copyWith(mode: event.mode));
  }
}
