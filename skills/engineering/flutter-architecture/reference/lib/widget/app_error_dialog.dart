import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/widget/app_confirm_dialog.dart';

abstract final class AppErrorDialog {
  /// [message] is already translated: `result.errorKey.tr(context)`.
  static Future<void> show(BuildContext context, {required String message}) {
    return AppConfirmDialog.show(
      context,
      title: 'error_title'.tr(context),
      content: message,
      buttons: ConfirmButtons.gotIt,
    );
  }
}
