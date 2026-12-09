import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/page/sample/sample_page_controller.dart';
import 'package:flutter_example/page/sample/sample_page_factory.dart';
import 'package:flutter_example/service/domain/enum/sample_api_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../repository/fake_sample_repository.dart';

/// The Page's coordination, tested without any widget.
void main() {
  late FakeSampleRepository repository;
  late SamplePageController controller;

  setUp(() async {
    repository = FakeSampleRepository();
    controller = createSamplePageController(
      AppDependencies(sampleRepository: repository),
    );
    controller.init();
    await pumpEventQueue();
  });

  tearDown(() => controller.dispose());

  test('select: the list highlights it and the detail loads it', () async {
    controller.select('2');
    await pumpEventQueue();

    expect(controller.selectedId, '2');
    expect(controller.list.bloc.state.selectedId, '2');
    expect(controller.detail.bloc.state.item?.title, 'Second');
  });

  test('select(null) clears the highlight and loads nothing', () async {
    controller.select('2');
    await pumpEventQueue();
    controller.select(null);
    await pumpEventQueue();

    expect(controller.selectedId, isNull);
    expect(controller.list.bloc.state.selectedId, isNull);
    expect(repository.detailCalls, 1);
  });

  test('refresh with nothing selected reloads only the list', () async {
    final result = await controller.refresh();

    expect(result.isSuccess, isTrue);
    expect(repository.listCalls, 2);
    expect(repository.detailCalls, 0);
  });

  test('refresh with a selection reloads both', () async {
    controller.select('1');
    await pumpEventQueue();

    final result = await controller.refresh();

    expect(result.isSuccess, isTrue);
    expect(repository.listCalls, 2);
    expect(repository.detailCalls, 2);
  });

  test('refresh: a failing detail gives its own reason', () async {
    controller.select('1');
    await pumpEventQueue();
    repository.detailError = SampleApiError.notFound;

    final result = await controller.refresh();

    expect(result.isSuccess, isFalse);
    expect(result.errorKey, 'sample_not_found');
  });

  test('refresh: both failing gives one result, the first failure', () async {
    controller.select('1');
    await pumpEventQueue();
    repository.listError = SampleApiError.unexpected;
    repository.detailError = SampleApiError.notFound;

    final result = await controller.refresh();

    expect(result.isSuccess, isFalse);
    expect(result.errorKey, 'server_error');
  });

  test('applySearch queries the list with the keyword', () async {
    final result = await controller.applySearch('sec');

    expect(result.isSuccess, isTrue);
    expect(repository.listKeywords, [null, 'sec']);
    expect(controller.list.bloc.state.items.map((e) => e.title), ['Second']);
  });

  test('refresh after a search repeats the keyword', () async {
    await controller.applySearch('sec');

    await controller.refresh();

    expect(repository.listKeywords, [null, 'sec', 'sec']);
  });

  test('clearSearch empties the text and queries all', () async {
    controller.search.textController.text = 'sec';
    controller.search.changeText('sec');
    await controller.applySearch('sec');

    final result = await controller.clearSearch();

    expect(result.isSuccess, isTrue);
    expect(controller.search.text, '');
    expect(controller.search.textController.text, '');
    expect(repository.listKeywords, [null, 'sec', null]);
    expect(controller.list.bloc.state.items, hasLength(2));
  });

  test(
    'onDetailClosed clears the detail only if nothing is selected',
    () async {
      controller.select('1');
      await pumpEventQueue();

      controller.onDetailClosed();
      await pumpEventQueue();
      expect(controller.detail.bloc.state.item?.title, 'First');

      controller.select(null);
      await pumpEventQueue();
      controller.onDetailClosed();
      await pumpEventQueue();
      expect(controller.detail.bloc.state.item, isNull);
    },
  );
}
