import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';

/// Builds SampleEditSheet's Controller and everything under it. Called once
/// per opening, by the sheet, which then loads the item to edit. The route
/// builder of the Page that opens the sheet binds [deps] and hands the Page
/// `() => createSampleEditSheetController(deps)`.
SampleEditController createSampleEditSheetController(AppDependencies deps) {
  return SampleEditController(
    bloc: SampleEditBloc(
      getSampleUsecase: GetSampleUsecase(
        sampleRepository: deps.sampleRepository,
      ),
      updateSampleUsecase: UpdateSampleUsecase(
        sampleRepository: deps.sampleRepository,
      ),
    ),
    converter: SampleApiErrorConvertUsecase(),
  );
}
