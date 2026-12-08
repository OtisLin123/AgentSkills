import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_example/router/app_go_router.dart';

/// Blocks the screen, Android back and iOS swipe back while a write runs.
/// Close it with [closeLoadingDialog] once the awaited result is in.
void showLoadingDialog(BuildContext context) {
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );
}

void closeLoadingDialog(BuildContext context) {
  AppGoRouter.instance.popAllDialog(context);
}
