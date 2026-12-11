import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleInviteMyCodeEvent {}

/// Make a new invite code for [userId], whose own tag is [userTag]. Used by
/// init, retry and reload: each one makes a new code.
class SampleInviteMyCodeFetchEvent extends SampleInviteMyCodeEvent {
  final String userId;
  final String userTag;
  final Completer<Either<SampleApiError, void>> onDone;

  SampleInviteMyCodeFetchEvent({
    required this.userId,
    required this.userTag,
    required this.onDone,
  });
}
