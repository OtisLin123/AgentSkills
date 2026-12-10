import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_controller.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/widget/app_notice.dart';

/// `/sample-invite`, a tab root: one module, no PageData, no result. It uses
/// the module's Controller directly, since there is nothing to coordinate.
class SampleInvitePage extends StatefulWidget {
  const SampleInvitePage({super.key, required this.create});

  /// Called once, in `initState`.
  final SampleInviteListController Function() create;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('sample_invite_title'.tr(context))),
      body: SampleInviteListView(
        controller: _controller,
        onInviteTap: _onInviteTap,
        onAccepted: _onAccepted,
        onDeclined: _onDeclined,
      ),
    );
  }
}
