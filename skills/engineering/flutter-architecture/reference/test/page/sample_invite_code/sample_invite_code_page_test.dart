import 'package:flutter/material.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_result_data.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_view.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/widget/sample_invite_code_camera.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_view.dart';
import 'package:flutter_example/page/sample_invite/sample_invite_page.dart';
import 'package:flutter_example/page/sample_invite_code/sample_invite_code_page.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/router/go_router_page.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/widget/sample_invite_code_image.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/boot_app.dart';
import '../../repository/fake_sample_repository.dart';

Finder inDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

Finder get closeButton => find.byKey(const Key('sample-invite-code-close'));

void main() {
  late FakeSampleRepository repository;

  /// Signs in, opens the Invites tab, then opens the code Page the way
  /// SampleInvitePage does, so the test holds the result Future
  /// (SampleInvitePage does not see it).
  Future<Future<SampleInviteCodePageResultData>> open(
    WidgetTester tester, {
    FakeSampleRepository? fake,
  }) async {
    repository = await bootApp(tester, repository: fake);
    AppController.instance.setUserId('test-user');
    AppController.instance.setUserTag('me');
    await tester.tap(find.byKey(const ValueKey('tab-sampleInvite')));
    await tester.pumpAndSettle();
    final result = AppNavigator.openSampleInviteCode(
      tester.element(find.byType(SampleInvitePage)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SampleInviteCodePage), findsOneWidget);
    return result;
  }

  String? shownCode(WidgetTester tester) => tester
      .widgetList<SampleInviteCodeImage>(
        find.byKey(const Key('sample-invite-my-code')),
      )
      .map((image) => image.data)
      .firstOrNull;

  Future<void> toReader(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('sample-invite-my-code-read')));
    await tester.pumpAndSettle();
    expect(find.byType(SampleInviteCodeReaderView), findsOneWidget);
  }

  void codeIn(WidgetTester tester, String code) => tester
      .widget<SampleInviteCodeCamera>(find.byType(SampleInviteCodeCamera))
      .onRead(code);

  testWidgets('opens on the user\'s code, made for the signed-in user and '
      'tag, over the TabBar', (tester) async {
    await open(tester);

    expect(repository.codeCalls, ['test-user me']);
    expect(find.byType(SampleInviteMyCodeView), findsOneWidget);
    expect(shownCode(tester), 'code-me');
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Read a code shows the reader; My code shows the code again, '
      'with a new one', (tester) async {
    await open(tester);

    await toReader(tester);
    expect(find.byType(SampleInviteMyCodeView), findsNothing);

    repository.myCode = 'code-new';
    await tester.tap(
      find.byKey(const Key('sample-invite-code-reader-my-code')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SampleInviteCodeReaderView), findsNothing);
    expect(shownCode(tester), 'code-new');
    expect(repository.codeCalls, hasLength(2));
  });

  testWidgets('making the code fails: the reason and Retry', (tester) async {
    await open(
      tester,
      fake: FakeSampleRepository()..codeError = SampleApiError.unexpected,
    );
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );

    repository.codeError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(shownCode(tester), 'code-me');
  });

  testWidgets('X on the user\'s code returns closed', (tester) async {
    final result = await open(tester);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.byType(SampleInviteCodePage), findsNothing);
    expect((await result).isRead, isFalse);
  });

  testWidgets('X on the reader returns closed', (tester) async {
    final result = await open(tester);
    await toReader(tester);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.byType(SampleInviteCodePage), findsNothing);
    expect((await result).isRead, isFalse);
  });

  testWidgets('Android back returns closed', (tester) async {
    final result = await open(tester);
    await toReader(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(SampleInviteCodePage), findsNothing);
    expect((await result).isRead, isFalse);
  });

  testWidgets('a code that resolves closes the Page with its invite', (
    tester,
  ) async {
    final result = await open(tester);
    await toReader(tester);

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();

    expect(find.byType(SampleInviteCodePage), findsNothing);
    final read = await result;
    expect(read.isRead, isTrue);
    expect(read.inviteId, 'invite-1');
    expect(read.sampleId, '1');
    expect(read.title, 'Join First');
    expect(read.fromName, 'Alice');
    expect(read.status, SampleInviteStatus.pending);
    expect(repository.codeParameterCalls, ['test-user code-alice']);
    expect(repository.inviteFromCalls, ['test-user alice']);
  });

  testWidgets('a code that fails: an error dialog, the reader stays; back '
      'still returns closed', (tester) async {
    final result = await open(tester);
    await toReader(tester);
    repository.codeParameterError = SampleApiError.codeExpired;

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();

    expect(
      inDialog('This code has expired. Ask for a new one.'),
      findsOneWidget,
    );
    await tester.tap(inDialog('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(SampleInviteCodeReaderView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect((await result).isRead, isFalse);
  });

  testWidgets('a cold deep link: X goes to the Invites tab', (tester) async {
    await bootApp(tester, location: GoRouterPage.sampleInviteCode.path);
    expect(find.byType(SampleInviteCodePage), findsOneWidget);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.byType(SampleInviteCodePage), findsNothing);
    expect(find.byType(SampleInvitePage), findsOneWidget);
  });

  testWidgets(
    'iOS: a full-screen modal has no swipe back; X still returns closed',
    (tester) async {
      final result = await open(tester);

      await tester.dragFrom(const Offset(5, 400), const Offset(390, 0));
      await tester.pumpAndSettle();
      expect(find.byType(SampleInviteCodePage), findsOneWidget);

      await tester.tap(closeButton);
      await tester.pumpAndSettle();
      expect((await result).isRead, isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
