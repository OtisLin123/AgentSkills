import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_view.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/widget/sample_invite_code_camera.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

Finder inDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

void main() {
  late FakeSampleRepository repository;

  SampleInviteCodeReaderController build() {
    final controller = SampleInviteCodeReaderController(
      bloc: SampleInviteCodeReaderBloc(
        resolveSampleInviteCodeUsecase: ResolveSampleInviteCodeUsecase(
          sampleRepository: repository,
        ),
      ),
      converter: SampleApiErrorConvertUsecase(),
      userId: 'user-1',
      userTag: 'me',
    );
    addTearDown(controller.dispose);
    return controller;
  }

  Future<List<SampleInviteEntities>> pumpView(
    WidgetTester tester,
    SampleInviteCodeReaderController controller, {
    VoidCallback? onMyCodeTap,
  }) async {
    final read = <SampleInviteEntities>[];
    await tester.pumpWidget(
      localizedApp(
        SampleInviteCodeReaderView(
          controller: controller,
          onRead: read.add,
          onMyCodeTap: onMyCodeTap ?? () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    return read;
  }

  /// What the camera does when a code is in view: it calls this many times
  /// a second.
  void codeIn(WidgetTester tester, String code) => tester
      .widget<SampleInviteCodeCamera>(find.byType(SampleInviteCodeCamera))
      .onRead(code);

  Future<void> closeDialog(WidgetTester tester) async {
    await tester.tap(inDialog('Got it'));
    await tester.pumpAndSettle();
  }

  setUp(() => repository = FakeSampleRepository());

  testWidgets('no camera access: the reader says so', (tester) async {
    await pumpView(tester, build());

    expect(
      find.text('Allow camera access in Settings to read invite codes.'),
      findsOneWidget,
    );
    expect(find.text('My code'), findsOneWidget);
  });

  testWidgets('a code that comes in again and again: a spinner while it '
      'resolves, then the invite is reported once', (tester) async {
    final read = await pumpView(tester, build());
    repository.holdCodeParameter = Completer<void>();

    codeIn(tester, 'code-alice');
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const Key('sample-invite-code-reader-resolving')),
      findsOneWidget,
    );
    // The same code keeps coming in meanwhile, and another one.
    codeIn(tester, 'code-alice');
    codeIn(tester, 'code-carol');

    repository.holdCodeParameter?.complete();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('sample-invite-code-reader-resolving')),
      findsNothing,
    );
    expect(read.map((invite) => invite.fromName), ['Alice']);
    expect(read.single.status, SampleInviteStatus.pending);
    expect(repository.codeParameterCalls, ['user-1 code-alice']);

    codeIn(tester, 'code-carol');
    await tester.pumpAndSettle();
    expect(read, hasLength(1));
  });

  testWidgets('an expired code: one error dialog, nothing reported; another '
      'code still resolves', (tester) async {
    final read = await pumpView(tester, build());
    repository.codeParameterError = SampleApiError.codeExpired;

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();
    expect(
      inDialog('This code has expired. Ask for a new one.'),
      findsOneWidget,
    );
    expect(read, isEmpty);
    await closeDialog(tester);

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(repository.codeParameterCalls, ['user-1 code-alice']);

    repository.codeParameterError = null;
    codeIn(tester, 'code-carol');
    await tester.pumpAndSettle();
    expect(read.map((invite) => invite.status), [SampleInviteStatus.accepted]);
  });

  testWidgets('a failure that is not the code\'s (a lost connection): one '
      'error dialog; the same code is tried again only after the retry '
      'delay', (tester) async {
    final read = await pumpView(tester, build());
    repository.codeParameterError = SampleApiError.unknown;

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await closeDialog(tester);

    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(repository.codeParameterCalls, ['user-1 code-alice']);

    repository.codeParameterError = null;
    await tester.pump(const Duration(seconds: 3));
    codeIn(tester, 'code-alice');
    await tester.pumpAndSettle();
    expect(repository.codeParameterCalls, [
      'user-1 code-alice',
      'user-1 code-alice',
    ]);
    expect(read.map((invite) => invite.id), ['invite-1']);
  });

  testWidgets('the user\'s own code: an error dialog, nothing reported', (
    tester,
  ) async {
    final read = await pumpView(tester, build());

    codeIn(tester, 'code-me');
    await tester.pumpAndSettle();
    expect(inDialog('This is your own code.'), findsOneWidget);
    expect(read, isEmpty);
    expect(repository.inviteFromCalls, isEmpty);
  });

  testWidgets('My code reports onMyCodeTap', (tester) async {
    var taps = 0;
    await pumpView(tester, build(), onMyCodeTap: () => taps++);

    await tester.tap(find.text('My code'));
    expect(taps, 1);
  });
}
