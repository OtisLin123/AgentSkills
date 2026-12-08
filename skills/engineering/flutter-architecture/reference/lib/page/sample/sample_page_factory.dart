import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_list_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/bloc/sample_detail_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/bloc/sample_list_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_controller.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'bloc/sample_page_bloc.dart';
import 'sample_page_controller.dart';

class SamplePageControllers {
  SamplePageControllers({
    required this.page,
    required this.list,
    required this.detail,
  });

  final SamplePageController page;
  final SampleListController list;
  final SampleDetailController detail;
}

abstract final class SamplePageFactory {
  static SamplePageControllers create(AppDependencies deps) {
    final converter = SampleApiErrorConvertUsecase();
    return SamplePageControllers(
      page: SamplePageController(bloc: SamplePageBloc()),
      list: SampleListController(
        bloc: SampleListBloc(
          getSampleListUsecase: GetSampleListUsecase(
            sampleRepository: deps.sampleRepository,
          ),
        ),
        converter: converter,
      ),
      detail: SampleDetailController(
        bloc: SampleDetailBloc(
          getSampleUsecase: GetSampleUsecase(
            sampleRepository: deps.sampleRepository,
          ),
        ),
        converter: converter,
      ),
    );
  }
}
