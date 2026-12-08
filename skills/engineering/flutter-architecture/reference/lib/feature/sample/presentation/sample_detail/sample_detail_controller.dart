import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_detail_bloc.dart';
import 'bloc/sample_detail_event.dart';

class SampleDetailController {
  final SampleDetailBloc bloc;
  final IApiErrorConvertUsecase<SampleApiError> converter;
  SampleDetailController({required this.bloc, required this.converter});

  /// Needs an id to load, so it fetches nothing: the Page calls [load].
  void init() {}

  void dispose() {
    bloc.close();
  }

  /// Called by the Page.
  void load(String id) {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleDetailFetchEvent(id: id, onDone: completer));
  }

  /// Called by the Page, e.g. after the item was edited or on refresh. The
  /// detail shows the outcome through state either way; the Page awaits the
  /// result only when it decides something from it.
  Future<ActionResult> reload() async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleDetailReloadEvent(onDone: completer));

    final result = await completer.future;

    if (result.isLeft) {
      return ActionResult.failure(errorKey(result.left));
    }
    return const ActionResult.success();
  }

  /// The retry button.
  void retry() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleDetailReloadEvent(onDone: completer));
  }

  /// Called by the Page.
  void clear() {
    bloc.add(SampleDetailClearEvent());
  }

  String errorKey(SampleApiError? error) {
    return converter.message(error ?? converter.unknownError);
  }
}
