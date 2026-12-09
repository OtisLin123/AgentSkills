import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_state.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/sample_search_controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Controller owns the field's UI controllers (R-CTRL-8).
void main() {
  test('the text buffer starts from the text in state', () {
    final controller = SampleSearchController(
      bloc: SampleSearchBloc(initialState: SampleSearchState(text: 'sec')),
    );
    addTearDown(controller.dispose);

    expect(controller.textController.text, 'sec');
  });

  test('clear empties the text buffer and the BLoC together', () async {
    final controller = SampleSearchController(bloc: SampleSearchBloc());
    addTearDown(controller.dispose);
    controller.textController.text = 'sec';
    controller.changeText('sec');
    await pumpEventQueue();

    controller.clear();
    expect(controller.textController.text, '');
    await pumpEventQueue();
    expect(controller.text, '');
  });

  test('dispose disposes the text controller and the focus node', () {
    final controller = SampleSearchController(bloc: SampleSearchBloc())
      ..dispose();

    expect(
      () => controller.textController.addListener(() {}),
      throwsFlutterError,
    );
    expect(() => controller.focusNode.addListener(() {}), throwsFlutterError);
  });
}
