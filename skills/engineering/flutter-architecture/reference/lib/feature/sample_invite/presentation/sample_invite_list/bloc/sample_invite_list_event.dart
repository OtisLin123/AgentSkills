import 'dart:async';

import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';

abstract class SampleInviteListEvent {}

/// Load the invites [userId] received. Used by init and retry.
class SampleInviteListFetchEvent extends SampleInviteListEvent {
  final String userId;
  final Completer<Either<SampleInviteApiError, void>> onDone;

  SampleInviteListFetchEvent({required this.userId, required this.onDone});
}

/// Accept the invite [id] for [userId].
class SampleInviteListAcceptEvent extends SampleInviteListEvent {
  final String userId;
  final String id;
  final Completer<Either<SampleInviteApiError, void>> onDone;

  SampleInviteListAcceptEvent({
    required this.userId,
    required this.id,
    required this.onDone,
  });
}

/// Decline the invite [id] for [userId].
class SampleInviteListDeclineEvent extends SampleInviteListEvent {
  final String userId;
  final String id;
  final Completer<Either<SampleInviteApiError, void>> onDone;

  SampleInviteListDeclineEvent({
    required this.userId,
    required this.id,
    required this.onDone,
  });
}
