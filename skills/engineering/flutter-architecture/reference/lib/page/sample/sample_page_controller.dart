import 'bloc/sample_page_bloc.dart';
import 'bloc/sample_page_event.dart';

class SamplePageController {
  final SamplePageBloc bloc;
  SamplePageController({required this.bloc});

  void init() {}

  void dispose() {
    bloc.close();
  }

  void select(String? id) {
    bloc.add(SamplePageSelectEvent(id: id));
  }

  /// Shows a [select] only after the BLoC handled it: read it in a later
  /// callback, never right after calling [select].
  String? get selectedId => bloc.state.selectedId;
}
