import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleListEvent {}

/// Load (or reload) the list. Used by init, retry and reload.
class SampleListFetchEvent extends SampleListEvent {
  final Completer<Either<SampleApiError, void>> onDone;

  SampleListFetchEvent({required this.onDone});
}

/// Highlight [id], or nothing when `null`.
class SampleListSelectEvent extends SampleListEvent {
  final String? id;

  SampleListSelectEvent({required this.id});
}
