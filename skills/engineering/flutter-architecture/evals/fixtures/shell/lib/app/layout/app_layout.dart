import 'package:flutter/widgets.dart';

/// The only breakpoint definition in the app (R-RESP-1).
abstract final class AppLayout {
  /// Width at and above which the layout is wide.
  static const double wideBreakpoint = 600;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;
}
