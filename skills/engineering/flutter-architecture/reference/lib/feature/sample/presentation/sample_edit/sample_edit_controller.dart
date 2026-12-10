import 'dart:async';

import 'package:flutter/widgets.dart';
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

  /// The title field's editing buffer. It lives here, not in the field
  /// (R-CTRL-8): [load] fills it with the loaded title, and [dispose]
  /// disposes it. The View hands it to the field; the BLoC's title stays the
  /// truth that [save] sends. [dispose] sets it to null, so a load that
  /// finishes after the Page left writes nothing.
  TextEditingController? _title = TextEditingController();
  TextEditingController? get titleController => _title;

  /// Needs an id to load, so it fetches nothing: the Page calls [load].
  void init() {}

  void dispose() {
    _title?.dispose();
    _title = null;
    bloc.close();
  }

  /// Called by the Page. Once the item has loaded, fills the title field
  /// from it: the field is drawn only after the load, so it shows the loaded
  /// title from its first frame, and typing never races the fill. Callers
  /// need not await it; the outcome shows through state.
  Future<void> load(String id) async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditFetchEvent(id: id, onDone: completer));
    await _fillTitleWhenLoaded(completer);
  }

  /// The retry button: loads the item asked for again, then fills the title
  /// field like [load].
  Future<void> retry() async {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleEditReloadEvent(onDone: completer));
    await _fillTitleWhenLoaded(completer);
  }

  Future<void> _fillTitleWhenLoaded(
    Completer<Either<SampleApiError, void>> completer,
  ) async {
    final result = await completer.future;
    if (result.isLeft) return;
    // The handler emits in the same step it completes onDone (R-CTRL-7).
    // Null when the Page left while the load ran.
    _title?.text = bloc.state.title;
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
