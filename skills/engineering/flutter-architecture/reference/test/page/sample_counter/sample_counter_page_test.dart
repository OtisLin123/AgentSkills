import 'package:flutter/material.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_result_data.dart';
import 'package:flutter_example/page/sample/sample_page.dart';
import 'package:flutter_example/page/sample_counter/sample_counter_page.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/boot_app.dart';

void main() {
  Future<Future<SampleCounterPageResultData>> openAndCountTo2(
    WidgetTester tester,
  ) async {
    await bootApp(tester);
    final result = AppNavigator.openSampleCounter(
      tester.element(find.byType(SamplePage)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('add'));
    await tester.tap(find.text('add'));
    await tester.pump();
    return result;
  }

  testWidgets('AppBar back returns the count', (tester) async {
    final result = await openAndCountTo2(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect((await result).value, 2);
  });

  testWidgets('Android back returns the count', (tester) async {
    final result = await openAndCountTo2(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect((await result).value, 2);
  });

  testWidgets('iOS swipe back still works and returns the count', (
    tester,
  ) async {
    final result = await openAndCountTo2(tester);

    await tester.dragFrom(const Offset(5, 400), const Offset(390, 0));
    await tester.pumpAndSettle();

    expect(find.byType(SampleCounterPage), findsNothing);
    expect((await result).value, 2);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('iOS slow drag that is let go halfway stays on the page', (
    tester,
  ) async {
    final result = await openAndCountTo2(tester);
    var done = false;
    result.then((_) => done = true);

    final gesture = await tester.startGesture(const Offset(5, 400));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(SampleCounterPage), findsOneWidget);
    expect(done, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
