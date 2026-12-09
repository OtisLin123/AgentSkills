import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/get_sample_invite_list_usecase.dart';
import 'package:flutter_example/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_bloc.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_controller.dart';
import 'package:flutter_example/service/domain/usecase/sample_invite_api_error_convert_usecase.dart';

/// Builds SampleInvitePage's Controller and everything under it. Called once, by the Page.
/// One module and nothing to coordinate, so it returns the module's Controller.
/// [userId] is the signed-in user; the route builder reads it from
/// `AppController` and nothing below the factory does.
SampleInviteListController createSampleInvitePageController(
  AppDependencies deps, {
  required String userId,
}) {
  return SampleInviteListController(
    bloc: SampleInviteListBloc(
      getSampleInviteListUsecase: GetSampleInviteListUsecase(
        sampleRepository: deps.sampleRepository,
      ),
      manageSampleInviteUsecase: ManageSampleInviteUsecase(
        sampleRepository: deps.sampleRepository,
      ),
    ),
    converter: SampleInviteApiErrorConvertUsecase(),
    userId: userId,
  );
}
