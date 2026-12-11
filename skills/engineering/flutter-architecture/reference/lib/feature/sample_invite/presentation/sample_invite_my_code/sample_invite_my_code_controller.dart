import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_invite_my_code_bloc.dart';
import 'bloc/sample_invite_my_code_event.dart';

class SampleInviteMyCodeController {
  final SampleInviteMyCodeBloc bloc;
  final IApiErrorConvertUsecase<SampleApiError> converter;

  /// The signed-in user, and their own tag: the code is theirs. Fixed
  /// context, so it comes through the constructor (R-CTRL-6).
  final String userId;
  final String userTag;

  SampleInviteMyCodeController({
    required this.bloc,
    required this.converter,
    required this.userId,
    required this.userTag,
  });

  /// Makes the first code. The outcome shows through state.
  void init() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteMyCodeFetchEvent(
        userId: userId,
        userTag: userTag,
        onDone: completer,
      ),
    );
  }

  void dispose() {
    bloc.close();
  }

  /// The retry button. The outcome shows through state.
  void retry() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteMyCodeFetchEvent(
        userId: userId,
        userTag: userTag,
        onDone: completer,
      ),
    );
  }

  /// Called by the shell each time the code shows again: makes a new one,
  /// since an old code expires. The old code stays on screen meanwhile; the
  /// outcome shows through state either way, so the shell awaits the result
  /// only when it decides something from it.
  Future<ActionResult> reload() async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteMyCodeFetchEvent(
        userId: userId,
        userTag: userTag,
        onDone: completer,
      ),
    );
    final result = await completer.future;
    if (result.isLeft) {
      return ActionResult.failure(errorKey(result.left));
    }
    return const ActionResult.success();
  }

  /// i18n key for an error kept in state.
  String errorKey(SampleApiError? error) {
    return converter.message(error ?? converter.unknownError);
  }
}
