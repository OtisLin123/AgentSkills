import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'sample_invite_code_reader_event.dart';
import 'sample_invite_code_reader_state.dart';

class SampleInviteCodeReaderBloc
    extends Bloc<SampleInviteCodeReaderEvent, SampleInviteCodeReaderState> {
  final ResolveSampleInviteCodeUsecase resolveSampleInviteCodeUsecase;

  /// How long a code that failed for a reason other than the code itself (a
  /// lost connection) waits before it is tried again.
  final Duration retryDelay;

  SampleInviteCodeReaderBloc({
    required this.resolveSampleInviteCodeUsecase,
    this.retryDelay = const Duration(seconds: 3),
    SampleInviteCodeReaderState? initialState,
  }) : super(initialState ?? SampleInviteCodeReaderState()) {
    on<SampleInviteCodeReaderResolveEvent>(
      _onSampleInviteCodeReaderResolveEvent,
    );
    on<SampleInviteCodeReaderRetryEvent>(_onSampleInviteCodeReaderRetryEvent);
  }

  /// Failures that say the code itself is bad: trying it again gives the
  /// same answer, so it waits until another code was read.
  static const Set<SampleApiError> _badCode = {
    SampleApiError.codeNotFound,
    SampleApiError.codeExpired,
    SampleApiError.ownCode,
  };

  Timer? _retryTimer;

  /// A code it does not accept (one is running, one resolved, or it was
  /// just rejected) completes at once and changes nothing (R-BLOC-5). A
  /// failure keeps the reader as it is: only the status and the rejected
  /// code change, and the error goes to whoever awaited `onDone`.
  Future<void> _onSampleInviteCodeReaderResolveEvent(
    SampleInviteCodeReaderResolveEvent event,
    Emitter<SampleInviteCodeReaderState> emit,
  ) async {
    if (!state.accepts(event.code)) {
      event.onDone.complete(Either.right(null));
      return;
    }
    _retryTimer?.cancel();
    emit(state.copyWith(resolveStatus: LoadStatus.inProgress));

    final result = await resolveSampleInviteCodeUsecase.call(
      userId: event.userId,
      userTag: event.userTag,
      code: event.code,
    );
    if (result.isLeft) {
      final error = result.left?.error ?? SampleApiError.unknown;
      event.onDone.complete(Either.left(error));
      emit(
        state.copyWith(
          resolveStatus: LoadStatus.failed,
          rejectedCode: () => event.code,
        ),
      );
      if (!_badCode.contains(error)) {
        _retryTimer = Timer(
          retryDelay,
          () => add(SampleInviteCodeReaderRetryEvent(code: event.code)),
        );
      }
      return;
    }

    event.onDone.complete(Either.right(null));
    emit(
      state.copyWith(
        resolveStatus: LoadStatus.succeed,
        resolved: () => result.right,
      ),
    );
  }

  /// The retry delay passed: the code may be tried again, unless another
  /// code was rejected meanwhile.
  Future<void> _onSampleInviteCodeReaderRetryEvent(
    SampleInviteCodeReaderRetryEvent event,
    Emitter<SampleInviteCodeReaderState> emit,
  ) async {
    if (state.rejectedCode != event.code) return;
    emit(state.copyWith(rejectedCode: () => null));
  }

  @override
  Future<void> close() {
    _retryTimer?.cancel();
    return super.close();
  }
}
