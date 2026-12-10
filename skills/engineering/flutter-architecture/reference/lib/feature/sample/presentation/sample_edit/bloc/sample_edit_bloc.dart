import 'dart:async';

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
    on<SampleEditReloadEvent>(_onSampleEditReloadEvent);
    on<SampleEditTitleChangeEvent>(_onSampleEditTitleChangeEvent);
    on<SampleEditSaveEvent>(_onSampleEditSaveEvent);
  }

  Future<void> _onSampleEditFetchEvent(
    SampleEditFetchEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    await _fetch(event.id, event.onDone, emit);
  }

  Future<void> _onSampleEditReloadEvent(
    SampleEditReloadEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    final id = state.sampleId;
    if (id == null) {
      event.onDone.complete(Either.right(null));
      return;
    }
    await _fetch(id, event.onDone, emit);
  }

  Future<void> _fetch(
    String id,
    Completer<Either<SampleApiError, void>> onDone,
    Emitter<SampleEditState> emit,
  ) async {
    emit(
      state.copyWith(
        loadStatus: LoadStatus.inProgress,
        sampleId: () => id,
        error: () => null,
      ),
    );
    final result = await getSampleUsecase.call(id);
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      onDone.complete(Either.left(error));
      emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      return;
    }

    final item = result.right;
    onDone.complete(Either.right(null));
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

  /// A write. It never touches [SampleEditState.loadStatus], which means only
  /// how loading the item went: the View shows a Loading dialog around this
  /// and, on failure, an error dialog, while the form stays on screen.
  Future<void> _onSampleEditSaveEvent(
    SampleEditSaveEvent event,
    Emitter<SampleEditState> emit,
  ) async {
    final id = state.item?.id;
    if (id == null) {
      event.onDone.complete(Either.left(SampleApiError.unknown));
      return;
    }
    final result = await updateSampleUsecase.call(id: id, title: state.title);
    if (result.isLeft) {
      event.onDone.complete(
        Either.left(result.left?.error ?? SampleApiError.unknown),
      );
      return;
    }

    event.onDone.complete(Either.right(null));
    emit(state.copyWith(item: () => result.right));
  }
}
