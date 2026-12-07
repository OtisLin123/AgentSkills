import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/layout/app_layout.dart';

void main() {
  Future<bool> isWideAt(WidgetTester tester, double width) async {
    late bool result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Builder(
          builder: (context) {
            result = AppLayout.isWide(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('narrow below the breakpoint, wide at and above it', (
    tester,
  ) async {
    expect(await isWideAt(tester, AppLayout.wideBreakpoint - 1), isFalse);
    expect(await isWideAt(tester, AppLayout.wideBreakpoint), isTrue);
  });
}
