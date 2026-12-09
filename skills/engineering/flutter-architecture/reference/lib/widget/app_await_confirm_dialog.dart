import 'package:flutter/material.dart';
import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/router/app_go_router.dart';

/// A confirm dialog that stays open while the write runs: pressing Confirm
/// calls [onConfirm], turns Confirm into a spinner and disables Cancel, and
/// closes the dialog once the result is in. Use it when the design keeps the
/// confirm dialog on screen during the write; otherwise use
/// `AppConfirmDialog` followed by the Loading dialog.
///
/// Static widget: it only awaits the call it is given. The caller decides
/// what the result means (R-FLOW-1).
class AppAwaitConfirmDialog extends StatefulWidget {
  const AppAwaitConfirmDialog({
    super.key,
    this.title,
    required this.content,
    this.emphasis,
    this.confirmLabel,
    required this.onConfirm,
  });

  final String? title;
  final String content;

  /// A part of [content] shown in bold (a name), if the design asks for it.
  final String? emphasis;

  /// Replaces "Confirm" when the design names the action ("Send").
  final String? confirmLabel;
  final Future<ActionResult> Function() onConfirm;

  /// The write's result, or `null` when the user cancelled.
  static Future<ActionResult?> show(
    BuildContext context, {
    String? title,
    required String content,
    String? emphasis,
    String? confirmLabel,
    required Future<ActionResult> Function() onConfirm,
  }) {
    return showDialog<ActionResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AppAwaitConfirmDialog(
        title: title,
        content: content,
        emphasis: emphasis,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<AppAwaitConfirmDialog> createState() => _AppAwaitConfirmDialogState();
}

class _AppAwaitConfirmDialogState extends State<AppAwaitConfirmDialog> {
  bool _running = false;

  Future<void> _onConfirmTap() async {
    setState(() => _running = true);
    final result = await widget.onConfirm();
    if (!mounted) return;
    AppGoRouter.instance.pop<ActionResult>(context, pageResult: result);
  }

  Widget _content() {
    final emphasis = widget.emphasis;
    final at = emphasis == null ? -1 : widget.content.indexOf(emphasis);
    if (emphasis == null || at < 0) return Text(widget.content);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: widget.content.substring(0, at)),
          TextSpan(
            text: emphasis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: widget.content.substring(at + emphasis.length)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    // Blocks Android back and iOS swipe back while the write runs.
    return PopScope(
      canPop: !_running,
      child: AlertDialog(
        title: title == null ? null : Text(title),
        content: _content(),
        actions: [
          TextButton(
            key: const ValueKey('await-confirm-cancel'),
            onPressed: _running
                ? null
                : () => AppGoRouter.instance.pop<ActionResult>(context),
            child: Text('common_cancel'.tr(context)),
          ),
          TextButton(
            key: const ValueKey('await-confirm-confirm'),
            onPressed: _running ? null : _onConfirmTap,
            child: _running
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.confirmLabel ?? 'common_confirm'.tr(context)),
          ),
        ],
      ),
    );
  }
}
