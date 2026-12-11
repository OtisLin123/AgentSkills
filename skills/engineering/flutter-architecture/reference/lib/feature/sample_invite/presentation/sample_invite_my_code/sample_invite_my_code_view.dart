import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_invite_my_code_bloc.dart';
import 'bloc/sample_invite_my_code_state.dart';
import 'sample_invite_my_code_controller.dart';
import 'widget/sample_invite_code_image.dart';

/// The user's own invite code as a QR code, large and centred, for someone
/// to read with their camera; under
/// it the button that asks to read someone else's code instead, reported
/// through [onReadTap].
class SampleInviteMyCodeView extends StatelessWidget {
  const SampleInviteMyCodeView({
    super.key,
    required this.controller,
    required this.onReadTap,
  });

  final SampleInviteMyCodeController controller;
  final VoidCallback onReadTap;

  static const double codeSize = 240;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('sample_invite_my_code_hint'.tr(context)),
            const SizedBox(height: 16),
            SizedBox.square(
              dimension: codeSize,
              child:
                  BlocBuilder<SampleInviteMyCodeBloc, SampleInviteMyCodeState>(
                    bloc: controller.bloc,
                    builder: _code,
                  ),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              key: const Key('sample-invite-my-code-read'),
              onPressed: onReadTap,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text('sample_invite_code_reader_title'.tr(context)),
            ),
          ],
        ),
      ),
    );
  }

  /// The code; the reason and Retry when making it failed; a spinner only
  /// while there is no code yet, so a new code replaces the old one in place
  /// (R-VIEW-6).
  Widget _code(BuildContext context, SampleInviteMyCodeState state) {
    if (state.loadStatus == LoadStatus.failed) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            controller.errorKey(state.error).tr(context),
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: controller.retry,
            child: Text('retry'.tr(context)),
          ),
        ],
      );
    }
    final code = state.code;
    if (code == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return SampleInviteCodeImage(
      key: const Key('sample-invite-my-code'),
      data: code.code,
      size: codeSize,
    );
  }
}
