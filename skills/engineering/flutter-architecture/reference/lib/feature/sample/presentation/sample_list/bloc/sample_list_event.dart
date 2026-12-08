import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleListEvent {}

/// Load the samples matching [keyword]; `null` or empty loads all. Used by
/// init and search.
class SampleListFetchEvent extends SampleListEvent {
  final String? keyword;
  final Completer<Either<SampleApiError, void>> onDone;

  SampleListFetchEvent({required this.keyword, required this.onDone});
}

/// Load again with the keyword in state. Used by retry and reload.
class SampleListReloadEvent extends SampleListEvent {
  final Completer<Either<SampleApiError, void>> onDone;

  SampleListReloadEvent({required this.onDone});
}

/// Highlight [id], or nothing when `null`.
class SampleListSelectEvent extends SampleListEvent {
  final String? id;

  SampleListSelectEvent({required this.id});
}
