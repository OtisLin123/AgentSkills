import 'package:flutter/widgets.dart';

/// The only breakpoint definition in the app.
abstract final class AppLayout {
  static const double wideBreakpoint = 600;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;
}
