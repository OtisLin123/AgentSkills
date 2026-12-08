import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SampleSearchBloc bloc;

  setUp(() => bloc = SampleSearchBloc());

  tearDown(() => bloc.close());

  test('text change keeps the typed text', () async {
    bloc.add(SampleSearchTextChangeEvent(text: 'sec'));
    await pumpEventQueue();

    expect(bloc.state.text, 'sec');
  });

  test('clear empties the text', () async {
    bloc.add(SampleSearchTextChangeEvent(text: 'sec'));
    bloc.add(SampleSearchClearEvent());
    await pumpEventQueue();

    expect(bloc.state.text, '');
  });
}
