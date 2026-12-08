import 'bloc/sample_counter_bloc.dart';
import 'bloc/sample_counter_event.dart';

class SampleCounterController {
  SampleCounterController({required this.bloc});

  final SampleCounterBloc bloc;

  void dispose() {
    bloc.close();
  }

  void add() {
    bloc.add(SampleCounterAddEvent(value: 1));
  }

  void minus() {
    bloc.add(SampleCounterMinusEvent(value: 1));
  }

  int getValue() {
    return bloc.state.value;
  }
}
