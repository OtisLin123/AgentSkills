import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_controller.dart';
import 'bloc/sample_invite_code_page_bloc.dart';
import 'bloc/sample_invite_code_page_event.dart';
import 'bloc/sample_invite_code_page_state.dart';

/// The Page's logic: which of its two modules shows, the user's own code or
/// the reader. It owns both module Controllers ([init] and [dispose] cover
/// them); the Page widget reads [myCode] and [reader] only to hand them to
/// their Views. What follows a code that was read is not decided here: the
/// Page returns the invite to whoever opened it (R-PAGE-6).
class SampleInviteCodePageController {
  SampleInviteCodePageController({
    required this.bloc,
    required this.myCode,
    required this.reader,
  });

  final SampleInviteCodePageBloc bloc;
  final SampleInviteMyCodeController myCode;
  final SampleInviteCodeReaderController reader;

  /// The user's own code shows first, so its first code is made now.
  void init() {
    myCode.init();
    reader.init();
  }

  void dispose() {
    bloc.close();
    myCode.dispose();
    reader.dispose();
  }

  /// The My Code module's Read button: the reader replaces it.
  void showReader() {
    bloc.add(
      SampleInviteCodePageShowEvent(mode: SampleInviteCodePageMode.reader),
    );
  }

  /// The reader's My Code button: the user's own code shows again, with a
  /// new code, since an old one expires. The old code stays until the new
  /// one is in (R-VIEW-6).
  void showMyCode() {
    bloc.add(
      SampleInviteCodePageShowEvent(mode: SampleInviteCodePageMode.myCode),
    );
    myCode.reload();
  }

  /// Shows a switch only after the BLoC handled it: read it in a later
  /// callback, never right after calling [showReader] or [showMyCode].
  SampleInviteCodePageMode get mode => bloc.state.mode;
}
