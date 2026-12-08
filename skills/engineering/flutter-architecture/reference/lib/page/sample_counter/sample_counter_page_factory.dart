import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_bloc.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_state.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/sample_counter_controller.dart';

/// Builds SampleCounterPage's Controller. Called once, by the Page.
SampleCounterController createSampleCounterPageController() {
  return SampleCounterController(
    bloc: SampleCounterBloc(SampleCounterState(value: 0)),
  );
}
