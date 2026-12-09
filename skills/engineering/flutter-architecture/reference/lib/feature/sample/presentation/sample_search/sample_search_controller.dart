import 'package:flutter/widgets.dart';
import 'bloc/sample_search_bloc.dart';
import 'bloc/sample_search_event.dart';

class SampleSearchController {
  final SampleSearchBloc bloc;

  /// The field's editing buffer and focus. They live here, not in the field
  /// (R-CTRL-8): [clear] empties the visible text together with the BLoC and
  /// moves focus, and tests reach them through the Controller. The View hands
  /// them to the field; [dispose] disposes them. The BLoC's text stays the
  /// truth that [text] reads.
  final TextEditingController textController;
  final FocusNode focusNode = FocusNode();

  SampleSearchController({required this.bloc})
    : textController = TextEditingController(text: bloc.state.text);

  /// Nothing to load.
  void init() {}

  void dispose() {
    textController.dispose();
    focusNode.dispose();
    bloc.close();
  }

  void changeText(String text) {
    bloc.add(SampleSearchTextChangeEvent(text: text));
  }

  /// Called by the Page. Empties the field and the BLoC together, and drops
  /// focus: clearing ends the search, so the keyboard closes.
  void clear() {
    textController.clear();
    focusNode.unfocus();
    bloc.add(SampleSearchClearEvent());
  }

  /// What is typed. Read it when the user acts (the Search button), never
  /// right after [changeText] or [clear].
  String get text => bloc.state.text;
}
