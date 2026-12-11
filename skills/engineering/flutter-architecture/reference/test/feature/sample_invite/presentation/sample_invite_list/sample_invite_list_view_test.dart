import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/get_sample_invite_list_usecase.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_state.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

/// Records the intents the View sends. [accept] and [decline] answer with
/// [result]; set [hold] to keep them in flight until the test completes it.
class FakeSampleInviteListController implements SampleInviteListController {
  FakeSampleInviteListController(SampleInviteListState state)
    : bloc = SampleInviteListBloc(
        getSampleInviteListUsecase: GetSampleInviteListUsecase(
          sampleRepository: FakeSampleRepository(),
        ),
        manageSampleInviteUsecase: ManageSampleInviteUsecase(
          sampleRepository: FakeSampleRepository(),
        ),
        initialState: state,
      );

  @override
  final SampleInviteListBloc bloc;
  @override
  final converter = SampleApiErrorConvertUsecase();

  int retryCalls = 0;
  final List<String> accepted = [];
  final List<String> declined = [];
  ActionResult result = const ActionResult.success();
  Completer<void>? hold;

  @override
  void retry() => retryCalls++;

  @override
  Future<ActionResult> accept(String id) async {
    accepted.add(id);
    await hold?.future;
    return result;
  }

  @override
  Future<ActionResult> decline(String id) async {
    declined.add(id);
    await hold?.future;
    return result;
  }

  @override
  String errorKey(SampleApiError? error) =>
      converter.message(error ?? converter.unknownError);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

SampleInviteListState loaded() => SampleInviteListState(
  loadStatus: LoadStatus.succeed,
  items: [
    SampleInviteEntities(
      id: 'invite-7',
      sampleId: '7',
      title: 'Join Seven',
      fromName: 'Alice',
      status: SampleInviteStatus.pending,
    ),
  ],
);

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    FakeSampleInviteListController controller, {
    ValueChanged<String>? onInviteTap,
    ValueChanged<String>? onAccepted,
    ValueChanged<String>? onDeclined,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        SampleInviteListView(
          controller: controller,
          onInviteTap: onInviteTap ?? (_) {},
          onAccepted: onAccepted ?? (_) {},
          onDeclined: onDeclined ?? (_) {},
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('loading shows a spinner', (tester) async {
    await pumpView(
      tester,
      FakeSampleInviteListController(SampleInviteListState()),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failed shows the converter message and retry calls retry()', (
    tester,
  ) async {
    final controller = FakeSampleInviteListController(
      SampleInviteListState(
        loadStatus: LoadStatus.failed,
        error: SampleApiError.unauthorized,
      ),
    );
    await pumpView(tester, controller);

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    expect(controller.retryCalls, 1);
  });

  testWidgets('empty shows the empty text', (tester) async {
    await pumpView(
      tester,
      FakeSampleInviteListController(
        SampleInviteListState(loadStatus: LoadStatus.succeed),
      ),
    );
    expect(find.text('No invites'), findsOneWidget);
  });

  testWidgets('rows render and a tap reports the sample id', (tester) async {
    String? tapped;
    await pumpView(
      tester,
      FakeSampleInviteListController(loaded()),
      onInviteTap: (id) => tapped = id,
    );

    expect(find.text('From Alice'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    await tester.tap(find.text('Join Seven'));
    expect(tapped, '7');
  });

  testWidgets(
    'accept: no confirm; Loading shows while it runs, closes, then onAccepted',
    (tester) async {
      final controller = FakeSampleInviteListController(loaded());
      final accepted = <String>[];
      var loadingWhenAccepted = true;
      await pumpView(
        tester,
        controller,
        onAccepted: (title) {
          accepted.add(title);
          loadingWhenAccepted = Navigator.of(
            tester.element(find.byType(SampleInviteListView)),
          ).canPop();
        },
      );
      final gate = Completer<void>();
      controller.hold = gate;

      await tester.tap(find.text('Accept'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(controller.accepted, ['invite-7']);
      expect(accepted, isEmpty);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(accepted, ['Join Seven']);
      expect(loadingWhenAccepted, isFalse, reason: 'Loading closes first');
    },
  );

  testWidgets('decline: cancelling the confirm does nothing', (tester) async {
    final controller = FakeSampleInviteListController(loaded());
    var declinedCalls = 0;
    await pumpView(tester, controller, onDeclined: (_) => declinedCalls++);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.text('Decline the invite to Join Seven?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(controller.declined, isEmpty);
    expect(declinedCalls, 0);
  });

  testWidgets(
    'decline: the confirm dialog stays open with a spinner while it runs, '
    'closes, then onDeclined',
    (tester) async {
      final controller = FakeSampleInviteListController(loaded());
      final declined = <String>[];
      var dialogOpenWhenDeclined = true;
      await pumpView(
        tester,
        controller,
        onDeclined: (title) {
          declined.add(title);
          dialogOpenWhenDeclined = Navigator.of(
            tester.element(find.byType(SampleInviteListView)),
          ).canPop();
        },
      );
      final gate = Completer<void>();
      controller.hold = gate;

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pump();

      expect(find.text('Decline the invite to Join Seven?'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final cancel = tester.widget<TextButton>(
        find.byKey(const ValueKey('await-confirm-cancel')),
      );
      expect(cancel.onPressed, isNull, reason: 'Cancel is disabled');
      expect(controller.declined, ['invite-7']);
      expect(declined, isEmpty);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(declined, ['Join Seven']);
      expect(
        dialogOpenWhenDeclined,
        isFalse,
        reason: 'the dialog closes first',
      );
    },
  );

  testWidgets('a failed decline closes the confirm dialog, then shows the '
      'error dialog', (tester) async {
    final controller = FakeSampleInviteListController(loaded())
      ..result = const ActionResult.failure('server_error');
    var declinedCalls = 0;
    await pumpView(tester, controller, onDeclined: (_) => declinedCalls++);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Decline the invite to Join Seven?'), findsNothing);
    expect(find.text('Error'), findsOneWidget);
    expect(declinedCalls, 0);
  });

  testWidgets('a failed write shows one error dialog and the list stays', (
    tester,
  ) async {
    final controller = FakeSampleInviteListController(loaded())
      ..result = const ActionResult.failure('server_error');
    var acceptedCalls = 0;
    await pumpView(tester, controller, onAccepted: (_) => acceptedCalls++);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Error'), findsOneWidget);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(acceptedCalls, 0);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Join Seven'), findsOneWidget);
  });
}
