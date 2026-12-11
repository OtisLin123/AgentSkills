import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/widget/sample_invite_code_camera.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/page/sample_invite/sample_invite_page.dart';
import 'package:flutter_example/page/sample_invite_code/sample_invite_code_page.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/boot_app.dart';
import '../../repository/fake_sample_repository.dart';

Finder get invite1 => find.byKey(const Key('sample-invite-item-invite-1'));
Finder get invite2 => find.byKey(const Key('sample-invite-item-invite-2'));

Finder inDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

Finder inSnackBar(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));

bool dialogShown() => find.byType(Dialog).evaluate().isNotEmpty;

/// Signs in, then opens the Invites tab: the tab's Page is built on its
/// first visit, so it reads the userId set before.
Future<FakeSampleRepository> bootOnInvites(WidgetTester tester) async {
  final repository = await bootApp(tester);
  AppController.instance.setUserId('test-user');
  AppController.instance.setUserTag('me');
  await tester.tap(find.byKey(const ValueKey('tab-sampleInvite')));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('the Invites tab opens and loads for the signed-in user', (
    tester,
  ) async {
    final repository = await bootOnInvites(tester);

    expect(find.byType(SampleInvitePage), findsOneWidget);
    expect(invite1, findsOneWidget);
    expect(invite2, findsOneWidget);
    expect(repository.inviteListUserIds, ['test-user']);
  });

  testWidgets('accept shows a SnackBar and removes the row', (tester) async {
    final repository = await bootOnInvites(tester);

    await tester.tap(find.byKey(const Key('sample-invite-accept-invite-1')));
    await tester.pumpAndSettle();

    expect(find.text('Joined Join First'), findsOneWidget);
    expect(invite1, findsNothing);
    expect(invite2, findsOneWidget);
    expect(find.byType(SampleInvitePage), findsOneWidget);
    expect(repository.manageInviteUserIds, ['test-user']);
    expect(repository.manageInviteCalls, ['invite-1:ACCEPT']);
  });

  testWidgets('a failed decline shows the error dialog and keeps the row', (
    tester,
  ) async {
    final repository = await bootOnInvites(tester);
    repository.manageInviteError = SampleApiError.notFound;

    await tester.tap(find.byKey(const Key('sample-invite-decline-invite-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('This sample no longer exists'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(invite2, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(repository.manageInviteCalls, ['invite-2:DECLINE']);
  });

  testWidgets('a row tap opens that sample in the Sample tab', (tester) async {
    await bootOnInvites(tester);

    await tester.tap(find.text('Join Second'));
    await tester.pumpAndSettle();

    expect(find.byType(SampleDetailView), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('sample-detail-title')),
        matching: find.text('Second'),
        matchRoot: true,
      ),
      findsOneWidget,
    );
    expect(
      GoRouter.of(
        tester.element(find.byType(SamplePage)),
      ).routeInformationProvider.value.uri.path,
      '/sample/2',
    );
  });

  group('invite code', () {
    /// Taps the code button, Read a code, and lets [code] come in.
    Future<void> readCode(WidgetTester tester, String code) async {
      await tester.tap(find.byKey(const Key('sample-invite-code')));
      await tester.pumpAndSettle();
      expect(find.byType(SampleInviteCodePage), findsOneWidget);
      await tester.tap(find.byKey(const Key('sample-invite-my-code-read')));
      await tester.pumpAndSettle();
      tester
          .widget<SampleInviteCodeCamera>(find.byType(SampleInviteCodeCamera))
          .onRead(code);
      await tester.pumpAndSettle();
    }

    testWidgets('a pending invite: the code Page closes, the confirm dialog '
        'names it; Accept accepts it through the list, says so, and the list '
        'reloads', (tester) async {
      final repository = await bootOnInvites(tester);
      await readCode(tester, 'code-alice');

      expect(find.byType(SampleInviteCodePage), findsNothing);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text(
            "Accept Alice's invite to Join First?",
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );

      final gate = Completer<void>();
      repository.holdManageInvite = gate;
      await tester.tap(inDialog('Accept'));
      await tester.pump();
      expect(dialogShown(), isTrue, reason: 'stays open while accepting');
      gate.complete();
      await tester.pumpAndSettle();

      expect(dialogShown(), isFalse);
      expect(repository.manageInviteCalls, ['invite-1:ACCEPT']);
      expect(inSnackBar('Joined Join First'), findsOneWidget);
      expect(repository.inviteListUserIds, hasLength(2), reason: 'reloaded');
      expect(invite1, findsNothing);
      expect(invite2, findsOneWidget);
    });

    testWidgets('a pending invite, then Cancel: no write, no reload', (
      tester,
    ) async {
      final repository = await bootOnInvites(tester);
      await readCode(tester, 'code-alice');

      await tester.tap(inDialog('Cancel'));
      await tester.pumpAndSettle();

      expect(dialogShown(), isFalse);
      expect(repository.manageInviteCalls, isEmpty);
      expect(repository.inviteListUserIds, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a failed accept: an error dialog, no notice, no reload', (
      tester,
    ) async {
      final repository = await bootOnInvites(tester);
      await readCode(tester, 'code-alice');
      repository.manageInviteError = SampleApiError.unexpected;

      await tester.tap(inDialog('Accept'));
      await tester.pumpAndSettle();

      expect(
        inDialog('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      await tester.tap(inDialog('Got it'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(repository.inviteListUserIds, hasLength(1));
      expect(invite1, findsOneWidget);
    });

    testWidgets('an accepted invite: no dialog, its sample opens in the '
        'Sample Edit sheet; closed without a save, no reload', (tester) async {
      final repository = await bootOnInvites(tester);
      await readCode(tester, 'code-carol');

      expect(find.byType(SampleInviteCodePage), findsNothing);
      expect(dialogShown(), isFalse);
      expect(find.byType(SampleEditSheet), findsOneWidget);
      final title = find.descendant(
        of: find.byType(SampleEditSheet),
        matching: find.byKey(const Key('sample-edit-title')),
      );
      expect(tester.widget<TextField>(title).controller?.text, 'Second');
      expect(repository.manageInviteCalls, isEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SampleEditSheet), findsNothing);
      expect(repository.inviteListUserIds, hasLength(1), reason: 'no reload');
    });

    testWidgets('an accepted invite, saved in the sheet: the list reloads', (
      tester,
    ) async {
      final repository = await bootOnInvites(tester);
      await readCode(tester, 'code-carol');

      await tester.enterText(
        find.descendant(
          of: find.byType(SampleEditSheet),
          matching: find.byKey(const Key('sample-edit-title')),
        ),
        'Renamed',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(SampleEditSheet),
          matching: find.text('Save'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(SampleEditSheet), findsNothing);
      expect(repository.inviteListUserIds, hasLength(2), reason: 'reloaded');
    });

    testWidgets('closed without a code: nothing happens', (tester) async {
      final repository = await bootOnInvites(tester);
      await tester.tap(find.byKey(const Key('sample-invite-code')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('sample-invite-code-close')));
      await tester.pumpAndSettle();

      expect(find.byType(SampleInviteCodePage), findsNothing);
      expect(find.byType(SampleInvitePage), findsOneWidget);
      expect(dialogShown(), isFalse);
      expect(find.byType(SampleEditSheet), findsNothing);
      expect(repository.inviteListUserIds, hasLength(1));
    });
  });
}
