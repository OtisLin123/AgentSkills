import 'package:flutter/material.dart';

import 'bottom_action_bar.dart';

/// How this app tells the user something finished (saved, accepted, sent).
/// Every success notice goes through here, so its look changes in one place
/// (R-FLOW-1). The reference shows a floating SnackBar.
abstract final class AppNotice {
  /// [message] is already translated. Replaces the notice still showing.
  /// A shell that sits above a barrier (a sheet) gives itself a Scaffold so
  /// the notice shows on it. Set [aboveBottomActionBar] when the shell hosts
  /// a module with a [BottomActionBar], so the notice floats just above the
  /// buttons instead of covering them.
  static void show(
    BuildContext context, {
    required String message,
    bool aboveBottomActionBar = false,
  }) {
    // A floating SnackBar already sits above the bottom safe area; the bar
    // does not, so take that part off.
    final aboveBar =
        (BottomActionBar.height - MediaQuery.paddingOf(context).bottom).clamp(
          0.0,
          BottomActionBar.height,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: aboveBottomActionBar
              ? EdgeInsets.fromLTRB(16, 0, 16, aboveBar)
              : null,
        ),
      );
  }
}
