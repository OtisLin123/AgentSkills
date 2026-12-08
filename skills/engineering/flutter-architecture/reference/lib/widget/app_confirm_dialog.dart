import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/router/app_go_router.dart';

enum ConfirmButtons { cancelConfirm, cancelOk, gotIt }

/// Which button closed the dialog.
enum ConfirmAction {
  cancel('common_cancel'),
  confirm('common_confirm'),
  ok('common_ok'),
  gotIt('common_got_it');

  final String labelKey;
  const ConfirmAction(this.labelKey);
}

/// Static widget: it only returns which button was pressed. The caller does
/// the work.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    this.title,
    required this.content,
    required this.buttons,
  });

  final String? title;
  final String content;
  final ConfirmButtons buttons;

  /// `null` when dismissed without pressing a button.
  static Future<ConfirmAction?> show(
    BuildContext context, {
    String? title,
    required String content,
    required ConfirmButtons buttons,
  }) {
    return showDialog<ConfirmAction>(
      context: context,
      builder: (context) =>
          AppConfirmDialog(title: title, content: content, buttons: buttons),
    );
  }

  List<ConfirmAction> get _actions {
    switch (buttons) {
      case ConfirmButtons.cancelConfirm:
        return [ConfirmAction.cancel, ConfirmAction.confirm];
      case ConfirmButtons.cancelOk:
        return [ConfirmAction.cancel, ConfirmAction.ok];
      case ConfirmButtons.gotIt:
        return [ConfirmAction.gotIt];
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(content),
      actions: [
        for (final action in _actions)
          TextButton(
            onPressed: () => AppGoRouter.instance.pop<ConfirmAction>(
              context,
              pageResult: action,
            ),
            child: Text(action.labelKey.tr(context)),
          ),
      ],
    );
  }
}
