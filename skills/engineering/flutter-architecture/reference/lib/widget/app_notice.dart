import 'package:flutter/material.dart';

/// How this app tells the user something finished (saved, accepted, sent).
/// Every success notice goes through here, so its look changes in one place
/// (R-FLOW-1). The reference shows a SnackBar.
abstract final class AppNotice {
  /// [message] is already translated. Replaces the notice still showing.
  /// Shows on the nearest Scaffold: a shell that sits above a barrier (a
  /// sheet) gives itself one so the notice shows above it.
  static void show(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
