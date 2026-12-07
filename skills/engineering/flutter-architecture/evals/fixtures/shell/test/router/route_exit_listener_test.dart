import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/router/route_exit_listener.dart';

void main() {
  testWidgets('onExit runs after the pop animation, not when it starts',
      (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    var exits = 0;
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigator,
      home: const Text('home'),
    ));
    navigator.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => RouteExitListener(
        onExit: () => exits++,
        child: const Text('detail'),
      ),
    ));
    await tester.pumpAndSettle();

    navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('detail'), findsOneWidget, reason: 'still animating out');
    expect(exits, 0);

    await tester.pumpAndSettle();
    expect(find.text('detail'), findsNothing);
    expect(exits, 1);
  });
}
