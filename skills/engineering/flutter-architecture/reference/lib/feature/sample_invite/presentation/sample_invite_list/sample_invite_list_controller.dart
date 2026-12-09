import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_invite_list_bloc.dart';
import 'bloc/sample_invite_list_event.dart';

class SampleInviteListController {
  final SampleInviteListBloc bloc;
  final IApiErrorConvertUsecase<SampleInviteApiError> converter;

  /// The signed-in user. The Router reads it from `AppController` and passes
  /// it in through the Page factory; this Controller puts it in each event.
  final String userId;
  SampleInviteListController({
    required this.bloc,
    required this.converter,
    required this.userId,
  });

  /// Loads the invites.
  void init() {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(SampleInviteListFetchEvent(userId: userId, onDone: completer));
  }

  void dispose() {
    bloc.close();
  }

  /// The retry button. The outcome shows through state.
  void retry() {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(SampleInviteListFetchEvent(userId: userId, onDone: completer));
  }

  Future<ActionResult> accept(String id) async {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(
      SampleInviteListAcceptEvent(userId: userId, id: id, onDone: completer),
    );

    final result = await completer.future;

    if (result.isLeft) {
      return ActionResult.failure(errorKey(result.left));
    }
    return const ActionResult.success();
  }

  Future<ActionResult> decline(String id) async {
    final completer = Completer<Either<SampleInviteApiError, void>>();
    bloc.add(
      SampleInviteListDeclineEvent(userId: userId, id: id, onDone: completer),
    );

    final result = await completer.future;

    if (result.isLeft) {
      return ActionResult.failure(errorKey(result.left));
    }
    return const ActionResult.success();
  }

  /// i18n key for an error kept in state.
  String errorKey(SampleInviteApiError? error) {
    return converter.message(error ?? converter.unknownError);
  }
}
