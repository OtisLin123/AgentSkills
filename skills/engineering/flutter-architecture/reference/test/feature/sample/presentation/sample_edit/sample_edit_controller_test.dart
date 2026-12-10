import 'package:flutter_example/feature/sample/domain/usecase/get_sample_usecase.dart';
import 'package:flutter_example/feature/sample/domain/usecase/update_sample_usecase.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_example/service/domain/usecase/sample_api_error_convert_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../repository/fake_sample_repository.dart';

/// The Controller owns the title field's editing buffer (R-CTRL-8).
void main() {
  late FakeSampleRepository repository;

  SampleEditController create() {
    return SampleEditController(
      bloc: SampleEditBloc(
        getSampleUsecase: GetSampleUsecase(sampleRepository: repository),
        updateSampleUsecase: UpdateSampleUsecase(sampleRepository: repository),
      ),
      converter: SampleApiErrorConvertUsecase(),
    );
  }

  setUp(() => repository = FakeSampleRepository());

  test('load fills the title buffer from the loaded title', () async {
    final controller = create();
    addTearDown(controller.dispose);

    await controller.load('1');

    expect(controller.titleController?.text, 'First');
    expect(controller.bloc.state.title, 'First');
  });

  test('a failed load leaves the title buffer empty', () async {
    repository.detailError = SampleApiError.notFound;
    final controller = create();
    addTearDown(controller.dispose);

    await controller.load('1');

    expect(controller.titleController?.text, '');
  });

  test('leaving while the load runs writes nothing after dispose', () async {
    final controller = create();
    final loading = controller.load('1');

    controller.dispose();
    await loading;
    await pumpEventQueue();
  });

  test('dispose disposes the title controller and drops it', () {
    final controller = create();
    final title = controller.titleController;
    controller.dispose();

    expect(controller.titleController, isNull);
    expect(() => title?.addListener(() {}), throwsFlutterError);
  });

  test('retry after a failed load fills the title buffer', () async {
    repository.detailError = SampleApiError.notFound;
    final controller = create();
    addTearDown(controller.dispose);
    await controller.load('1');

    repository.detailError = null;
    await controller.retry();

    expect(controller.titleController?.text, 'First');
  });
}
