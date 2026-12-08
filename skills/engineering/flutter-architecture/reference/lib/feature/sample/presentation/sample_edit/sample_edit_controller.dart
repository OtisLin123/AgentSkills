import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/i_api_error_convert_usecase.dart';
import 'bloc/sample_edit_bloc.dart';
import 'bloc/sample_edit_event.dart';

class SampleEditController {
  final SampleEditBloc bloc;
  final IApiErrorConvertUsecase<SampleApiError> converter;
  SampleEditController({required this.bloc, required this.converter});

  /// Needs an id to load, so it fetches nothing: the Page calls [load].
  void init() {}

  void dispose() {
    bloc.close();
  }

  /// Called by the Page.
  void load(String id) {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditFetchEvent(id: id, onDone: completer));
  }

  void changeTitle(String title) {
    bloc.add(SampleEditTitleChangeEvent(title: title));
  }

  Future<ActionResult> save() async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditSaveEvent(onDone: completer));

    final result = await completer.future;

    if (result.isLeft) {
      return ActionResult.failure(
        converter.message(result.left ?? converter.unknownError),
      );
    }
    return const ActionResult.success();
  }

  String errorKey(SampleApiError? error) {
    return converter.message(error ?? converter.unknownError);
  }
}
