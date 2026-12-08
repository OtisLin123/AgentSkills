import 'dart:async';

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
    on<SampleListReloadEvent>(_onSampleListReloadEvent);
    on<SampleListSelectEvent>(_onSampleListSelectEvent);
  }

  Future<void> _onSampleListFetchEvent(
    SampleListFetchEvent event,
    Emitter<SampleListState> emit,
  ) async {
    await _fetch(event.keyword, event.onDone, emit);
  }

  Future<void> _onSampleListReloadEvent(
    SampleListReloadEvent event,
    Emitter<SampleListState> emit,
  ) async {
    await _fetch(state.keyword, event.onDone, emit);
  }

  Future<void> _onSampleListSelectEvent(
    SampleListSelectEvent event,
    Emitter<SampleListState> emit,
  ) async {
    emit(state.copyWith(selectedId: () => event.id));
  }

  /// Fetches run side by side, so an older response can arrive after a newer
  /// fetch started; only the newest fetch writes the result. It is told by a
  /// counter, not by comparing keywords: after A → B → A with the first A
  /// slow, the first A's response matches the keyword in state and would
  /// show old data, and `succeed`, while the second A is still loading.
  Future<void> _fetch(
    String? keyword,
    Completer<Either<SampleApiError, void>> onDone,
    Emitter<SampleListState> emit,
  ) async {
    final requestId = state.requestId + 1;
    emit(
      state.copyWith(
        loadStatus: LoadStatus.inProgress,
        keyword: () => keyword,
        requestId: requestId,
      ),
    );
    final result = await getSampleListUsecase.call(keyword: keyword);
    // A newer fetch started meanwhile: its result wins.
    final current = state.requestId == requestId;
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      onDone.complete(Either.left(error));
      if (current) {
        emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      }
      return;
    }

    onDone.complete(Either.right(null));
    if (current) {
      emit(
        state.copyWith(
          loadStatus: LoadStatus.succeed,
          items: result.right ?? const [],
          error: () => null,
        ),
      );
    }
  }
}
