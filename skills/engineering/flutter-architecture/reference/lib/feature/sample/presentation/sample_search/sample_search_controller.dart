import 'bloc/sample_search_bloc.dart';
import 'bloc/sample_search_event.dart';

class SampleSearchController {
  final SampleSearchBloc bloc;
  SampleSearchController({required this.bloc});

  /// Nothing to load.
  void init() {}

  void dispose() {
    bloc.close();
  }

  void changeText(String text) {
    bloc.add(SampleSearchTextChangeEvent(text: text));
  }

  /// Called by the Page.
  void clear() {
    bloc.add(SampleSearchClearEvent());
  }

  /// What is typed. Read it when the user acts (the Search button), never
  /// right after [changeText] or [clear].
  String get text => bloc.state.text;
}
