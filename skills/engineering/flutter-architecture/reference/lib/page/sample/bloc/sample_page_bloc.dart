import 'package:flutter_bloc/flutter_bloc.dart';
import 'sample_page_event.dart';
import 'sample_page_state.dart';

class SamplePageBloc extends Bloc<SamplePageEvent, SamplePageState> {
  SamplePageBloc({SamplePageState? initialState})
    : super(initialState ?? SamplePageState()) {
    on<SamplePageSelectEvent>(_onSamplePageSelectEvent);
  }

  Future<void> _onSamplePageSelectEvent(
    SamplePageSelectEvent event,
    Emitter<SamplePageState> emit,
  ) async {
    emit(state.copyWith(selectedId: () => event.id));
  }
}
