import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_bloc.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_event.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('add and minus change the value', () async {
    final bloc = SampleCounterBloc(SampleCounterState(value: 0));

    bloc.add(SampleCounterAddEvent(value: 1));
    bloc.add(SampleCounterAddEvent(value: 1));
    bloc.add(SampleCounterMinusEvent(value: 1));
    await pumpEventQueue();

    expect(bloc.state.value, 1);
    await bloc.close();
  });
}
