import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_list_bloc.dart';
import 'bloc/sample_list_event.dart';

class SampleListController {
  final SampleListBloc bloc;
  final IApiErrorConvertUsecase<SampleApiError> converter;
  SampleListController({required this.bloc, required this.converter});

  void init() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(onDone: completer));
  }

  void dispose() {
    bloc.close();
  }

  /// The retry button. The outcome shows through state.
  void retry() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(onDone: completer));
  }

  /// Called by the Page, e.g. after an item was edited or on refresh. The
  /// list shows the outcome through state either way; the Page awaits the
  /// result only when it decides something from it.
  Future<ActionResult> reload() async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(onDone: completer));

    final result = await completer.future;

    if (result.isLeft) {
      return ActionResult.failure(errorKey(result.left));
    }
    return const ActionResult.success();
  }

  /// Called by the Page.
  void setSelected(String? id) {
    bloc.add(SampleListSelectEvent(id: id));
  }

  /// i18n key for an error kept in state.
  String errorKey(SampleApiError? error) {
    return converter.message(error ?? converter.unknownError);
  }
}
