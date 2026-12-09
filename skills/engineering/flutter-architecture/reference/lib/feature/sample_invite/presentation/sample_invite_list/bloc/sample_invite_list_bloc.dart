import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_manage_type.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/get_sample_invite_list_usecase.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'sample_invite_list_event.dart';
import 'sample_invite_list_state.dart';

class SampleInviteListBloc
    extends Bloc<SampleInviteListEvent, SampleInviteListState> {
  final GetSampleInviteListUsecase getSampleInviteListUsecase;
  final ManageSampleInviteUsecase manageSampleInviteUsecase;
  SampleInviteListBloc({
    required this.getSampleInviteListUsecase,
    required this.manageSampleInviteUsecase,
    SampleInviteListState? initialState,
  }) : super(initialState ?? SampleInviteListState()) {
    on<SampleInviteListFetchEvent>(_onSampleInviteListFetchEvent);
    on<SampleInviteListAcceptEvent>(_onSampleInviteListAcceptEvent);
    on<SampleInviteListDeclineEvent>(_onSampleInviteListDeclineEvent);
  }

  Future<void> _onSampleInviteListFetchEvent(
    SampleInviteListFetchEvent event,
    Emitter<SampleInviteListState> emit,
  ) async {
    emit(state.copyWith(loadStatus: LoadStatus.inProgress, error: () => null));
    final result = await getSampleInviteListUsecase.call(userId: event.userId);
    if (result.isLeft) {
      final error = result.left?.error ?? SampleInviteApiError.unknown;
      event.onDone.complete(Either.left(error));
      emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      return;
    }

    event.onDone.complete(Either.right(null));
    emit(
      state.copyWith(
        loadStatus: LoadStatus.succeed,
        items: result.right ?? const [],
      ),
    );
  }

  Future<void> _onSampleInviteListAcceptEvent(
    SampleInviteListAcceptEvent event,
    Emitter<SampleInviteListState> emit,
  ) async {
    await _manage(
      event.userId,
      event.id,
      SampleInviteManageType.accept,
      event.onDone,
      emit,
    );
  }

  Future<void> _onSampleInviteListDeclineEvent(
    SampleInviteListDeclineEvent event,
    Emitter<SampleInviteListState> emit,
  ) async {
    await _manage(
      event.userId,
      event.id,
      SampleInviteManageType.decline,
      event.onDone,
      emit,
    );
  }

  /// A write on one invite. It never touches [SampleInviteListState.loadStatus]:
  /// the View shows a Loading dialog around it, and on failure an error
  /// dialog, while the list stays on screen. On success the invite leaves the
  /// list here, without fetching it again.
  Future<void> _manage(
    String userId,
    String id,
    SampleInviteManageType manageType,
    Completer<Either<SampleInviteApiError, void>> onDone,
    Emitter<SampleInviteListState> emit,
  ) async {
    final result = await manageSampleInviteUsecase.call(
      userId: userId,
      inviteId: id,
      manageType: manageType,
    );
    if (result.isLeft) {
      onDone.complete(
        Either.left(result.left?.error ?? SampleInviteApiError.unknown),
      );
      return;
    }

    onDone.complete(Either.right(null));
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            if (item.id != id) item,
        ],
      ),
    );
  }
}
