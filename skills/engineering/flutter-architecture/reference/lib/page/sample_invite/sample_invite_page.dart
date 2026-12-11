import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/feature/sample_invite/domain/enum/sample_invite_status.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_result_data.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet.dart';
import 'package:flutter_example/widget/app_await_confirm_dialog.dart';
import 'package:flutter_example/widget/app_error_dialog.dart';
import 'package:flutter_example/widget/app_notice.dart';

/// `/sample-invite`, a tab root: one module, no PageData, no result. It uses
/// the module's Controller directly, since there is nothing to coordinate.
///
/// The code button opens Sample Invite Code. That Page only reports the
/// invite a code was read for; this Page decides what follows.
class SampleInvitePage extends StatefulWidget {
  const SampleInvitePage({
    super.key,
    required this.create,
    required this.createEditSheet,
  });

  /// Called once, in `initState`.
  final SampleInviteListController Function() create;

  /// Builds the Sample Edit sheet's Controller, once per opening. Bound by
  /// the route builder like [create]; handed to `SampleEditSheet.show`.
  final SampleEditController Function() createEditSheet;

  @override
  State<SampleInvitePage> createState() => _SampleInvitePageState();
}

class _SampleInvitePageState extends State<SampleInvitePage> {
  late final SampleInviteListController _controller = widget.create();

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onInviteTap(String sampleId) {
    AppNavigator.showSampleDetail(context, sampleId: sampleId);
  }

  /// This Page reports a done write with a SnackBar and stays.
  void _onAccepted(String title) {
    AppNotice.show(
      context,
      message: 'sample_invite_accepted'.tr(context).re([title]),
    );
  }

  void _onDeclined(String title) {
    AppNotice.show(
      context,
      message: 'sample_invite_declined'.tr(context).re([title]),
    );
  }

  /// Opens Sample Invite Code and acts on what it reports:
  /// - a pending invite: confirm, accept it, say so, reload the list;
  /// - an invite the user already accepted (or a status this app does not
  ///   know): its sample opens in the Sample Edit sheet;
  /// - closed without a code: nothing.
  Future<void> _onCodeTap() async {
    final result = await AppNavigator.openSampleInviteCode(context);
    if (!mounted || !result.isRead) return;
    if (result.status == SampleInviteStatus.pending) {
      await _confirmAccept(result);
    } else {
      await _openSample(result.sampleId);
    }
  }

  /// The confirm dialog stays open while accepting, through the list
  /// module's own write. Cancel does nothing; a failure is an error dialog.
  /// On success a notice, and the list loads again from the server: the
  /// invite may be newer than the list on screen (R-FLOW-3).
  Future<void> _confirmAccept(SampleInviteCodePageResultData read) async {
    final result = await AppAwaitConfirmDialog.show(
      context,
      content: 'sample_invite_code_accept_confirm'.tr(context).re([
        read.fromName,
        read.title,
      ]),
      emphasis: read.title,
      confirmLabel: 'sample_invite_accept'.tr(context),
      onConfirm: () => _controller.accept(read.inviteId),
    );
    if (result == null || !mounted) return;
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
      return;
    }
    _onAccepted(read.title);
    // The list shows its reload through state; nothing to decide here.
    _controller.reload();
  }

  /// A different result, a different shell: the sample opens in the Sample
  /// Edit sheet. The list shows sample titles, so it reloads when anything
  /// was saved there.
  Future<void> _openSample(String sampleId) async {
    final result = await SampleEditSheet.show(
      context,
      id: sampleId,
      create: widget.createEditSheet,
    );
    if (!mounted) return;
    if (result.isChanged) _controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('sample_invite_title'.tr(context)),
        actions: [
          IconButton(
            key: const Key('sample-invite-code'),
            tooltip: 'sample_invite_code_open'.tr(context),
            icon: const Icon(Icons.qr_code),
            onPressed: _onCodeTap,
          ),
        ],
      ),
      body: SampleInviteListView(
        controller: _controller,
        onInviteTap: _onInviteTap,
        onAccepted: _onAccepted,
        onDeclined: _onDeclined,
      ),
    );
  }
}
