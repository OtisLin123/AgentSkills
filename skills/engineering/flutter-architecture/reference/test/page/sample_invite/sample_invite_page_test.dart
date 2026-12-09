import 'package:flutter/material.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/page/sample_invite/sample_invite_page.dart';
import 'package:flutter_example/service/domain/enum/sample_invite_api_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/boot_app.dart';
import '../../repository/fake_sample_repository.dart';

Finder get invite1 => find.byKey(const Key('sample-invite-item-invite-1'));
Finder get invite2 => find.byKey(const Key('sample-invite-item-invite-2'));

/// Signs in, then opens the Invites tab: the tab's Page is built on its
/// first visit, so it reads the userId set before.
Future<FakeSampleRepository> bootOnInvites(WidgetTester tester) async {
  final repository = await bootApp(tester);
  AppController.instance.setUserId('test-user');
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
    repository.manageInviteError = SampleInviteApiError.notFound;

    await tester.tap(find.byKey(const Key('sample-invite-decline-invite-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('This invite is no longer available'), findsOneWidget);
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
}
