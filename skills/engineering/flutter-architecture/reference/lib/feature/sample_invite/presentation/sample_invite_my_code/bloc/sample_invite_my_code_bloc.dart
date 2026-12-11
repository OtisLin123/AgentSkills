import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/generate_sample_invite_code_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'sample_invite_my_code_event.dart';
import 'sample_invite_my_code_state.dart';

class SampleInviteMyCodeBloc
    extends Bloc<SampleInviteMyCodeEvent, SampleInviteMyCodeState> {
  final GenerateSampleInviteCodeUsecase generateSampleInviteCodeUsecase;
  SampleInviteMyCodeBloc({
    required this.generateSampleInviteCodeUsecase,
    SampleInviteMyCodeState? initialState,
  }) : super(initialState ?? SampleInviteMyCodeState()) {
    on<SampleInviteMyCodeFetchEvent>(_onSampleInviteMyCodeFetchEvent);
  }

  /// The first code, Retry, and a new code each time the code shows again.
  /// The code on screen stays while a new one is made. Requests can overlap
  /// (switching back and forth), so only the newest one writes its answer
  /// (R-BLOC-3).
  Future<void> _onSampleInviteMyCodeFetchEvent(
    SampleInviteMyCodeFetchEvent event,
    Emitter<SampleInviteMyCodeState> emit,
  ) async {
    final requestId = state.requestId + 1;
    emit(
      state.copyWith(
        loadStatus: LoadStatus.inProgress,
        error: () => null,
        requestId: requestId,
      ),
    );
    final result = await generateSampleInviteCodeUsecase.call(
      userId: event.userId,
      userTag: event.userTag,
    );
    final current = state.requestId == requestId;
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      event.onDone.complete(Either.left(error));
      if (current) {
        emit(state.copyWith(loadStatus: LoadStatus.failed, error: () => error));
      }
      return;
    }

    event.onDone.complete(Either.right(null));
    if (current) {
      emit(
        state.copyWith(
          loadStatus: LoadStatus.succeed,
          code: () => result.right,
        ),
      );
    }
  }
}
