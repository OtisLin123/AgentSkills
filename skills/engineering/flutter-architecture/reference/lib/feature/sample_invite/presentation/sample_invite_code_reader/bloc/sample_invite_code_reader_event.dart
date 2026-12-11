import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';

abstract class SampleInviteCodeReaderEvent {}

/// [code] was read: find whose invite code it is and the invite they sent
/// [userId]. [userTag] is the user's own tag, to tell their own code.
class SampleInviteCodeReaderResolveEvent extends SampleInviteCodeReaderEvent {
  final String userId;
  final String userTag;
  final String code;
  final Completer<Either<SampleApiError, void>> onDone;

  SampleInviteCodeReaderResolveEvent({
    required this.userId,
    required this.userTag,
    required this.code,
    required this.onDone,
  });
}

/// The retry delay after [code] failed for a reason other than the code
/// itself has passed. Added by the BLoC itself, never by the Controller.
class SampleInviteCodeReaderRetryEvent extends SampleInviteCodeReaderEvent {
  final String code;

  SampleInviteCodeReaderRetryEvent({required this.code});
}
