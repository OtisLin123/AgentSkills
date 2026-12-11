import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/page/sample_invite_code/bloc/sample_invite_code_page_state.dart';
import 'package:flutter_example/page/sample_invite_code/sample_invite_code_page_factory.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../repository/fake_sample_repository.dart';

void main() {
  test('init makes the user\'s code; switching shows the reader, and back to '
      'the code makes a new one', () async {
    final repository = FakeSampleRepository();
    final controller = createSampleInviteCodePageController(
      AppDependencies(sampleRepository: repository),
      userId: 'user-1',
      userTag: 'me',
    );
    addTearDown(controller.dispose);

    controller.init();
    await pumpEventQueue();
    expect(controller.mode, SampleInviteCodePageMode.myCode);
    expect(repository.codeCalls, ['user-1 me']);
    expect(controller.myCode.bloc.state.code?.code, 'code-me');

    controller.showReader();
    await pumpEventQueue();
    expect(controller.mode, SampleInviteCodePageMode.reader);
    expect(repository.codeCalls, hasLength(1));

    repository.myCode = 'code-new';
    controller.showMyCode();
    await pumpEventQueue();
    expect(controller.mode, SampleInviteCodePageMode.myCode);
    expect(repository.codeCalls, hasLength(2));
    expect(controller.myCode.bloc.state.code?.code, 'code-new');
  });

  test('the reader resolves codes for the signed-in user and tag', () async {
    final repository = FakeSampleRepository();
    final controller = createSampleInviteCodePageController(
      AppDependencies(sampleRepository: repository),
      userId: 'user-1',
      userTag: 'me',
    );
    addTearDown(controller.dispose);

    final own = await controller.reader.read('code-me');
    expect(own?.errorKey, 'sample_invite_code_own');

    final found = await controller.reader.read('code-alice');
    expect(found?.isSuccess, isTrue);
    expect(controller.reader.resolved?.id, 'invite-1');
    expect(repository.codeParameterCalls, [
      'user-1 code-me',
      'user-1 code-alice',
    ]);
    expect(repository.inviteFromCalls, ['user-1 alice']);
  });
}
