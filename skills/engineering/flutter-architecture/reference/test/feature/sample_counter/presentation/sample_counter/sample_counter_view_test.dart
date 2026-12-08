import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_bloc.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/bloc/sample_counter_state.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/sample_counter_controller.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/sample_counter_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/localized_app.dart';

/// Records the intents the View sends.
class FakeSampleCounterController implements SampleCounterController {
  FakeSampleCounterController(int value)
    : bloc = SampleCounterBloc(SampleCounterState(value: value));

  @override
  final SampleCounterBloc bloc;

  int addCalls = 0;
  int minusCalls = 0;

  @override
  void add() => addCalls++;

  @override
  void minus() => minusCalls++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('shows the value; add and minus reach the Controller', (
    tester,
  ) async {
    final controller = FakeSampleCounterController(3);
    await tester.pumpWidget(
      localizedApp(SampleCounterView(controller: controller)),
    );
    await tester.pump();

    expect(find.byKey(const Key('sample-counter-value')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('add'));
    await tester.tap(find.text('minus'));
    await tester.tap(find.text('add'));
    expect(controller.addCalls, 2);
    expect(controller.minusCalls, 1);
  });
}
