import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'sample_detail_event.dart';
import 'sample_detail_state.dart';

class SampleDetailBloc extends Bloc<SampleDetailEvent, SampleDetailState> {
  final GetSampleUsecase getSampleUsecase;
  SampleDetailBloc({
    required this.getSampleUsecase,
    SampleDetailState? initialState,
  }) : super(initialState ?? SampleDetailState()) {
    on<SampleDetailFetchEvent>(_onSampleDetailFetchEvent);
    on<SampleDetailReloadEvent>(_onSampleDetailReloadEvent);
    on<SampleDetailClearEvent>(_onSampleDetailClearEvent);
  }

  Future<void> _onSampleDetailFetchEvent(
    SampleDetailFetchEvent event,
    Emitter<SampleDetailState> emit,
  ) async {
    await _fetch(event.id, event.onDone, emit);
  }

  Future<void> _onSampleDetailReloadEvent(
    SampleDetailReloadEvent event,
    Emitter<SampleDetailState> emit,
  ) async {
    final id = state.sampleId;
    if (id == null) {
      event.onDone.complete(Either.right(null));
      return;
    }
    await _fetch(id, event.onDone, emit);
  }

  Future<void> _onSampleDetailClearEvent(
    SampleDetailClearEvent event,
    Emitter<SampleDetailState> emit,
  ) async {
    emit(SampleDetailState());
  }

  Future<void> _fetch(
    String id,
    Completer<Either<SampleApiError, void>> onDone,
    Emitter<SampleDetailState> emit,
  ) async {
    final keep = state.item?.id == id ? state.item : null;
    emit(
      state.copyWith(
        loadStatus: LoadStatus.inProgress,
        sampleId: () => id,
        item: () => keep,
        error: () => null,
      ),
    );
    final result = await getSampleUsecase.call(id);
    // A newer selection or a clear arrived meanwhile: its result wins.
    final current = state.sampleId == id;
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      onDone.complete(Either.left(error));
      if (current) {
        emit(
          state.copyWith(
            loadStatus: LoadStatus.failed,
            item: () => null,
            error: () => error,
          ),
        );
      }
      return;
    }

    onDone.complete(Either.right(null));
    if (current) {
      emit(
        state.copyWith(
          loadStatus: LoadStatus.succeed,
          item: () => result.right,
        ),
      );
    }
  }
}
