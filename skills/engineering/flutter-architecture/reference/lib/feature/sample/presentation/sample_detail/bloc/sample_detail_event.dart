import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleDetailEvent {}

class SampleDetailFetchEvent extends SampleDetailEvent {
  final String id;
  final Completer<Either<SampleApiError, void>> onDone;

  SampleDetailFetchEvent({required this.id, required this.onDone});
}

/// Fetch the shown item again. The BLoC knows which one.
class SampleDetailReloadEvent extends SampleDetailEvent {
  final Completer<Either<SampleApiError, void>> onDone;

  SampleDetailReloadEvent({required this.onDone});
}

/// Back to the placeholder.
class SampleDetailClearEvent extends SampleDetailEvent {}
