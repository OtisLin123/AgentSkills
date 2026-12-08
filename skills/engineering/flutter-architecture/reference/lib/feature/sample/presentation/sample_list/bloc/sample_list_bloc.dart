import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_list_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'sample_list_event.dart';
import 'sample_list_state.dart';

class SampleListBloc extends Bloc<SampleListEvent, SampleListState> {
  final GetSampleListUsecase getSampleListUsecase;
  SampleListBloc({
    required this.getSampleListUsecase,
    SampleListState? initialState,
  }) : super(initialState ?? SampleListState()) {
    on<SampleListFetchEvent>(_onSampleListFetchEvent);
    on<SampleListSelectEvent>(_onSampleListSelectEvent);
  }

  Future<void> _onSampleListFetchEvent(
    SampleListFetchEvent event,
    Emitter<SampleListState> emit,
  ) async {
    emit(state.copyWith(loadStatus: LoadStatus.inProgress));
    final result = await getSampleListUsecase.call();
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      event.onDone.complete(Either.left(error));
      emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      return;
    }

    event.onDone.complete(Either.right(null));
    emit(
      state.copyWith(
        loadStatus: LoadStatus.succeed,
        items: result.right ?? const [],
        error: () => null,
      ),
    );
  }

  Future<void> _onSampleListSelectEvent(
    SampleListSelectEvent event,
    Emitter<SampleListState> emit,
  ) async {
    emit(state.copyWith(selectedId: () => event.id));
  }
}
