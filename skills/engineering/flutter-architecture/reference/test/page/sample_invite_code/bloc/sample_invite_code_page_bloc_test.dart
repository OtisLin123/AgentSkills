import 'package:flutter_example/page/sample_invite_code/bloc/sample_invite_code_page_bloc.dart';
import 'package:flutter_example/page/sample_invite_code/bloc/sample_invite_code_page_event.dart';
import 'package:flutter_example/page/sample_invite_code/bloc/sample_invite_code_page_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'starts on the user\'s code and shows whichever mode it is told',
    () async {
      final bloc = SampleInviteCodePageBloc();
      addTearDown(bloc.close);
      expect(bloc.state.mode, SampleInviteCodePageMode.myCode);

      bloc.add(
        SampleInviteCodePageShowEvent(mode: SampleInviteCodePageMode.reader),
      );
      await pumpEventQueue();
      expect(bloc.state.mode, SampleInviteCodePageMode.reader);

      bloc.add(
        SampleInviteCodePageShowEvent(mode: SampleInviteCodePageMode.myCode),
      );
      await pumpEventQueue();
      expect(bloc.state.mode, SampleInviteCodePageMode.myCode);
    },
  );
}
