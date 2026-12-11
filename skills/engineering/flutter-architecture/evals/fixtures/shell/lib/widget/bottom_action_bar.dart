import 'package:flutter/material.dart';

/// The row of action buttons pinned to the bottom of a module (Sample Edit's
/// Save). Every bottom action bar is this widget, so its height lives in one
/// place and a notice can float just above it
/// (`AppNotice.show(..., aboveBottomActionBar: true)`, R-FLOW-1).
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  static const double buttonHeight = 40;
  static const EdgeInsets padding = EdgeInsets.fromLTRB(16, 8, 16, 16);

  /// From the bar's top edge to the bottom of the shell it sits in.
  static double get height => buttonHeight + padding.vertical;

  /// One full-width button, or a Row of them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(height: buttonHeight, child: child),
    );
  }
}
