import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_data.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_result_data.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_view.dart';
import 'package:flutter_example/feature/sample_invite/presentation/sample_invite_my_code/sample_invite_my_code_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'bloc/sample_invite_code_page_bloc.dart';
import 'bloc/sample_invite_code_page_state.dart';
import 'sample_invite_code_page_controller.dart';

/// `/sample-invite-code`, full screen over the TabBar: the user's own invite
/// code, or the reader for someone else's. Each module's button switches to
/// the other, through the Page Controller; X closes from either. A code that
/// resolves closes the Page with its invite; every other way of leaving
/// returns `closed`. What follows is the opener's choice (R-PAGE-6,
/// R-NAV-4).
class SampleInviteCodePage extends StatefulWidget {
  const SampleInviteCodePage({
    super.key,
    required this.create,
    required this.pageData,
  });

  /// Called once, in `initState`.
  final SampleInviteCodePageController Function() create;
  final SampleInviteCodePageData pageData;

  @override
  State<SampleInviteCodePage> createState() => _SampleInviteCodePageState();
}

class _SampleInviteCodePageState extends State<SampleInviteCodePage> {
  late final SampleInviteCodePageController _controller = widget.create();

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleInviteCodePageBloc, SampleInviteCodePageState>(
      bloc: _controller.bloc,
      builder: (context, state) {
        final reading = state.mode == SampleInviteCodePageMode.reader;
        return Scaffold(
          appBar: AppBar(
            // The close X is the Page's own, on the right, in either mode.
            automaticallyImplyLeading: false,
            title: Text(
              (reading
                      ? 'sample_invite_code_reader_title'
                      : 'sample_invite_my_code_title')
                  .tr(context),
            ),
            actions: [
              IconButton(
                key: const Key('sample-invite-code-close'),
                tooltip: 'common_close'.tr(context),
                icon: const Icon(Icons.close),
                onPressed: _onCloseTap,
              ),
            ],
          ),
          body: reading
              ? SampleInviteCodeReaderView(
                  controller: _controller.reader,
                  onRead: _onRead,
                  onMyCodeTap: _controller.showMyCode,
                )
              : SampleInviteMyCodeView(
                  controller: _controller.myCode,
                  onReadTap: _controller.showReader,
                ),
        );
      },
    );
  }

  void _onCloseTap() {
    AppNavigator.closeSampleInviteCode(
      context,
      const SampleInviteCodePageResultData.closed(),
    );
  }

  /// First write the result into the holder, then leave with it: the opener
  /// decides what follows (R-FLOW-1, R-FLOW-3).
  void _onRead(SampleInviteEntities invite) {
    final result = SampleInviteCodePageResultData.read(
      inviteId: invite.id,
      sampleId: invite.sampleId,
      title: invite.title,
      fromName: invite.fromName,
      status: invite.status,
    );
    widget.pageData.holder.value = result;
    AppNavigator.closeSampleInviteCode(context, result);
  }
}
