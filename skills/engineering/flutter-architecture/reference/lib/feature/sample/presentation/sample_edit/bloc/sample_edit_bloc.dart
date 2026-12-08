import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'sample_edit_event.dart';
import 'sample_edit_state.dart';

class SampleEditBloc extends Bloc<SampleEditEvent, SampleEditState> {
  final GetSampleUsecase getSampleUsecase;
  final UpdateSampleUsecase updateSampleUsecase;
  SampleEditBloc({
    required this.getSampleUsecase,
    required this.updateSampleUsecase,
    SampleEditState? initialState,
  }) : super(initialState ?? SampleEditState()) {
    on<SampleEditFetchEvent>(_onSampleEditFetchEvent);
    on<SampleEditTitleChangeEvent>(_onSampleEditTitleChangeEvent);
    on<SampleEditSaveEvent>(_onSampleEditSaveEvent);
  }

  Future<void> _onSampleEditFetchEvent(
    SampleEditFetchEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    emit(state.copyWith(loadStatus: LoadStatus.inProgress, error: () => null));
    final result = await getSampleUsecase.call(event.id);
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      event.onDone.complete(Either.left(error));
      emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      return;
    }

    final item = result.right;
    event.onDone.complete(Either.right(null));
    emit(
      state.copyWith(
        loadStatus: LoadStatus.succeed,
        item: () => item,
        title: item?.title ?? '',
      ),
    );
  }

  Future<void> _onSampleEditTitleChangeEvent(
    SampleEditTitleChangeEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    emit(state.copyWith(title: event.title));
  }

  /// The View shows a Loading dialog around this, so the form stays on
  /// screen: the View renders the form whenever [SampleEditState.item] is set.
  Future<void> _onSampleEditSaveEvent(
    SampleEditSaveEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    final id = state.item?.id;
    if (id == null) {
      event.onDone.complete(Either.left(SampleApiError.unknown));
      return;
    }
    emit(state.copyWith(loadStatus: LoadStatus.inProgress));
    final result = await updateSampleUsecase.call(id: id, title: state.title);
    if (result.isLeft) {
      event.onDone.complete(
        Either.left(result.left?.error ?? SampleApiError.unknown),
      );
      emit(state.copyWith(loadStatus: LoadStatus.failed));
      return;
    }

    event.onDone.complete(Either.right(null));
    emit(
      state.copyWith(loadStatus: LoadStatus.succeed, item: () => result.right),
    );
  }
}
