import 'package:flutter/material.dart';
import 'package:flutter_example/router/app_go_router.dart';
import 'package:flutter_example/widget/loading_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

/// Closing the Loading dialog closes dialogs only: a bottom sheet under it
/// stays open.
void main() {
  testWidgets('closeLoadingDialog closes the dialog and keeps the bottom '
      'sheet under it', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final home = tester.element(find.byType(Scaffold));
    showModalBottomSheet<void>(
      context: home,
      useRootNavigator: true,
      builder: (_) => const SizedBox(height: 200, child: Text('sheet')),
    );
    await tester.pumpAndSettle();
    final sheet = tester.element(find.text('sheet'));

    showLoadingDialog(sheet);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    closeLoadingDialog(sheet);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('sheet'), findsOneWidget);
  });

  testWidgets('popAllDialog closes every dialog above the sheet', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final home = tester.element(find.byType(Scaffold));
    showModalBottomSheet<void>(
      context: home,
      builder: (_) => const SizedBox(height: 200, child: Text('sheet')),
    );
    await tester.pumpAndSettle();
    final sheet = tester.element(find.text('sheet'));
    showDialog<void>(context: sheet, builder: (_) => const Text('first'));
    await tester.pumpAndSettle();
    showDialog<void>(context: sheet, builder: (_) => const Text('second'));
    await tester.pumpAndSettle();

    AppGoRouter.instance.popAllDialog(sheet);
    await tester.pumpAndSettle();

    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsNothing);
    expect(find.text('sheet'), findsOneWidget);
  });
}
