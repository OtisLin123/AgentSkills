import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_invite_code_reader_bloc.dart';
import 'bloc/sample_invite_code_reader_event.dart';

class SampleInviteCodeReaderController {
  final SampleInviteCodeReaderBloc bloc;
  final IApiErrorConvertUsecase<SampleApiError> converter;

  /// The signed-in user, and their own tag, to tell their own code.
  final String userId;
  final String userTag;

  SampleInviteCodeReaderController({
    required this.bloc,
    required this.converter,
    required this.userId,
    required this.userTag,
  });

  /// Nothing to load: the camera starts with the View, and codes come in
  /// through [read].
  void init() {}

  void dispose() {
    bloc.close();
  }

  /// The camera read [code]; tests call it directly, as the camera would.
  /// Returns `null` when the code is not taken: it is empty, one is
  /// resolving, one has resolved, or this one was just rejected. The camera
  /// reads the same code many times a second, so most reads end here.
  /// Otherwise the result of resolving it; on success [resolved] holds the
  /// invite.
  Future<ActionResult?> read(String code) async {
    if (code.isEmpty || !bloc.state.accepts(code)) return null;
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(
      SampleInviteCodeReaderResolveEvent(
        userId: userId,
        userTag: userTag,
        code: code,
        onDone: completer,
      ),
    );
    final result = await completer.future;
    if (result.isLeft) {
      return ActionResult.failure(
        converter.message(result.left ?? converter.unknownError),
      );
    }
    return const ActionResult.success();
  }

  /// The invite the code resolved to. Read it after awaiting [read], not
  /// before (R-CTRL-7).
  SampleInviteEntities? get resolved => bloc.state.resolved;
}
