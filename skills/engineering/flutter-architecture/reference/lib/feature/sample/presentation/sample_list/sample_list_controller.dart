import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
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

  /// Called by the Page, e.g. after an item was edited.
  void reload() {
    final completer = Completer<Either<SampleApiError, void>>();
    bloc.add(SampleListFetchEvent(onDone: completer));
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
