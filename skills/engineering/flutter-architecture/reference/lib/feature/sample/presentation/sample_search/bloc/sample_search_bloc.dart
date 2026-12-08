import 'package:flutter_bloc/flutter_bloc.dart';
import 'sample_search_event.dart';
import 'sample_search_state.dart';

class SampleSearchBloc extends Bloc<SampleSearchEvent, SampleSearchState> {
  SampleSearchBloc({SampleSearchState? initialState})
    : super(initialState ?? SampleSearchState()) {
    on<SampleSearchTextChangeEvent>(_onSampleSearchTextChangeEvent);
    on<SampleSearchClearEvent>(_onSampleSearchClearEvent);
  }

  Future<void> _onSampleSearchTextChangeEvent(
    SampleSearchTextChangeEvent event,
    Emitter<SampleSearchState> emit,
  ) async {
    emit(state.copyWith(text: event.text));
  }

  Future<void> _onSampleSearchClearEvent(
    SampleSearchClearEvent event,
    Emitter<SampleSearchState> emit,
  ) async {
    emit(state.copyWith(text: ''));
  }
}
