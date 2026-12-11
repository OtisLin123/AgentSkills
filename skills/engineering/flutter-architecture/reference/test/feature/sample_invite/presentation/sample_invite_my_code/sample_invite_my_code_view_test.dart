import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_code_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/generate_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/bloc/sample_invite_my_code_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/bloc/sample_invite_my_code_state.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_view.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/widget/sample_invite_code_image.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';
import '../../../../repository/fake_sample_repository.dart';

void main() {
  late FakeSampleRepository repository;

  // Built inside the test body, so its events run during pump().
  SampleInviteMyCodeController build({SampleInviteMyCodeState? state}) {
    final controller = SampleInviteMyCodeController(
      bloc: SampleInviteMyCodeBloc(
        generateSampleInviteCodeUsecase: GenerateSampleInviteCodeUsecase(
          sampleRepository: repository,
        ),
        initialState: state,
      ),
      converter: SampleApiErrorConvertUsecase(),
      userId: 'user-1',
      userTag: 'me',
    );
    addTearDown(controller.dispose);
    return controller;
  }

  Future<void> pumpView(
    WidgetTester tester,
    SampleInviteMyCodeController controller, {
    VoidCallback? onReadTap,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        SampleInviteMyCodeView(
          controller: controller,
          onReadTap: onReadTap ?? () {},
        ),
      ),
    );
    await tester.pump();
  }

  String? shownCode(WidgetTester tester) => tester
      .widgetList<SampleInviteCodeImage>(
        find.byKey(const Key('sample-invite-my-code')),
      )
      .map((image) => image.data)
      .firstOrNull;

  setUp(() => repository = FakeSampleRepository());

  testWidgets('init makes a code for the signed-in user and shows it', (
    tester,
  ) async {
    repository.holdCode = Completer<void>();
    final controller = build();
    await pumpView(tester, controller);
    controller.init();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.holdCode?.complete();
    await tester.pumpAndSettle();
    expect(repository.codeCalls, ['user-1 me']);
    expect(shownCode(tester), 'code-me');
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('failed shows the reason; Retry makes a code again', (
    tester,
  ) async {
    final controller = build(
      state: SampleInviteMyCodeState(
        loadStatus: LoadStatus.failed,
        error: SampleApiError.unexpected,
      ),
    );
    await pumpView(tester, controller);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.codeCalls, hasLength(1));
    expect(shownCode(tester), 'code-me');
  });

  testWidgets('a reload keeps the old code on screen, with no spinner', (
    tester,
  ) async {
    final controller = build(
      state: SampleInviteMyCodeState(
        loadStatus: LoadStatus.inProgress,
        code: SampleInviteCodeEntities(code: 'code-old'),
      ),
    );
    await pumpView(tester, controller);

    expect(shownCode(tester), 'code-old');
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Read a code reports onReadTap', (tester) async {
    var taps = 0;
    await pumpView(tester, build(), onReadTap: () => taps++);

    await tester.tap(find.text('Read a code'));
    expect(taps, 1);
  });
}
