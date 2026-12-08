import 'package:flutter_bloc/flutter_bloc.dart';
import 'sample_counter_event.dart';
import 'sample_counter_state.dart';

class SampleCounterBloc extends Bloc<SampleCounterEvent, SampleCounterState> {
  SampleCounterBloc(super.initialState) {
    on<SampleCounterAddEvent>(_onAddEvent);
    on<SampleCounterMinusEvent>(_onMinusEvent);
  }

  Future<void> _onAddEvent(
    SampleCounterAddEvent event,
    Emitter<SampleCounterState> emit,
  ) async {
    emit(state.copyWith(value: state.value + event.value));
  }

  Future<void> _onMinusEvent(
    SampleCounterMinusEvent event,
    Emitter<SampleCounterState> emit,
  ) async {
    emit(state.copyWith(value: state.value - event.value));
  }
}
