import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_bloc.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/bloc/sample_search_state.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/sample_search_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/sample_search_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';

/// Records the intents the View sends.
class FakeSampleSearchController implements SampleSearchController {
  FakeSampleSearchController(SampleSearchState state)
    : bloc = SampleSearchBloc(initialState: state),
      textController = TextEditingController(text: state.text);

  @override
  final SampleSearchBloc bloc;

  @override
  final TextEditingController textController;

  @override
  final FocusNode focusNode = FocusNode();

  final List<String> changes = [];

  @override
  String text = '';

  @override
  void changeText(String text) => changes.add(text);

  @override
  void dispose() {
    textController.dispose();
    focusNode.dispose();
    bloc.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder get field => find.byKey(const Key('sample-search-field'));

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(field).controller?.text ?? '';

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    SampleSearchController controller, {
    ValueChanged<String>? onSearch,
    VoidCallback? onClear,
  }) async {
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      localizedApp(
        SampleSearchView(
          controller: controller,
          onSearch: onSearch ?? (_) {},
          onClear: onClear ?? () {},
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('the field shows the Controller text buffer', (tester) async {
    await pumpView(
      tester,
      FakeSampleSearchController(SampleSearchState(text: 'sec')),
    );
    expect(fieldText(tester), 'sec');
  });

  testWidgets('typing reaches changeText', (tester) async {
    final controller = FakeSampleSearchController(SampleSearchState());
    await pumpView(tester, controller);

    await tester.enterText(field, 'sec');
    expect(controller.changes, ['sec']);
  });

  testWidgets('Search reports the controller text through onSearch', (
    tester,
  ) async {
    final controller = FakeSampleSearchController(SampleSearchState())
      ..text = 'sec';
    final searched = <String>[];
    await pumpView(tester, controller, onSearch: searched.add);

    await tester.tap(find.text('Search'));
    expect(searched, ['sec']);
  });

  testWidgets('Clear reports through onClear', (tester) async {
    var clearCalls = 0;
    await pumpView(
      tester,
      FakeSampleSearchController(SampleSearchState()),
      onClear: () => clearCalls++,
    );

    await tester.tap(find.text('Clear'));
    expect(clearCalls, 1);
  });

  // Built inside the test body: a BLoC made in setUp lives outside the
  // test's fake-async zone, and its events never run during pump().
  testWidgets('the field follows an outside clear and keeps what is typed', (
    tester,
  ) async {
    final controller = SampleSearchController(bloc: SampleSearchBloc());
    await pumpView(tester, controller);

    await tester.enterText(field, 'sec');
    await tester.pump();
    expect(controller.text, 'sec');
    expect(fieldText(tester), 'sec');

    controller.clear();
    await tester.pump();
    expect(fieldText(tester), '');
  });
}
