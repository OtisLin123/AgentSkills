import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleEditEvent {}

class SampleEditFetchEvent extends SampleEditEvent {
  final String id;
  final Completer<Either<SampleApiError, void>> onDone;

  SampleEditFetchEvent({required this.id, required this.onDone});
}

/// Fetch the asked-for item again (Retry). The BLoC knows which one.
class SampleEditReloadEvent extends SampleEditEvent {
  final Completer<Either<SampleApiError, void>> onDone;

  SampleEditReloadEvent({required this.onDone});
}

/// The title field changed.
class SampleEditTitleChangeEvent extends SampleEditEvent {
  final String title;

  SampleEditTitleChangeEvent({required this.title});
}

class SampleEditSaveEvent extends SampleEditEvent {
  final Completer<Either<SampleApiError, void>> onDone;

  SampleEditSaveEvent({required this.onDone});
}
