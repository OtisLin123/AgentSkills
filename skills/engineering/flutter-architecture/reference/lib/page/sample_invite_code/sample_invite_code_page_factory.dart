import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/generate_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/bloc/sample_invite_my_code_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_controller.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'bloc/sample_invite_code_page_bloc.dart';
import 'sample_invite_code_page_controller.dart';

/// Builds SampleInviteCodePage's Controller and everything under it. Called
/// once, by the Page. [userId] and [userTag] are the signed-in user; the
/// route builder reads them from `AppController` and nothing below the
/// factory does.
SampleInviteCodePageController createSampleInviteCodePageController(
  AppDependencies deps, {
  required String userId,
  required String userTag,
}) {
  final converter = SampleApiErrorConvertUsecase();
  return SampleInviteCodePageController(
    bloc: SampleInviteCodePageBloc(),
    myCode: SampleInviteMyCodeController(
      bloc: SampleInviteMyCodeBloc(
        generateSampleInviteCodeUsecase: GenerateSampleInviteCodeUsecase(
          sampleRepository: deps.sampleRepository,
        ),
      ),
      converter: converter,
      userId: userId,
      userTag: userTag,
    ),
    reader: SampleInviteCodeReaderController(
      bloc: SampleInviteCodeReaderBloc(
        resolveSampleInviteCodeUsecase: ResolveSampleInviteCodeUsecase(
          sampleRepository: deps.sampleRepository,
        ),
      ),
      converter: converter,
      userId: userId,
      userTag: userTag,
    ),
  );
}
