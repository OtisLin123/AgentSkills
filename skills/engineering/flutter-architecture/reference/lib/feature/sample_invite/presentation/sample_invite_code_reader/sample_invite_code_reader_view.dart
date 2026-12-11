import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/widget/app_error_dialog.dart';
import 'bloc/sample_invite_code_reader_bloc.dart';
import 'bloc/sample_invite_code_reader_state.dart';
import 'sample_invite_code_reader_controller.dart';
import 'widget/sample_invite_code_camera.dart';

/// The camera, full bleed, reading invite codes inside a square frame;
/// under the frame the button that asks for the user's own code instead,
/// reported through [onMyCodeTap]. Each code read is resolved to the invite
/// its owner sent: a failure is an error dialog and reading goes on; the
/// invite found is reported through [onRead], once.
class SampleInviteCodeReaderView extends StatelessWidget {
  const SampleInviteCodeReaderView({
    super.key,
    required this.controller,
    required this.onRead,
    required this.onMyCodeTap,
  });

  final SampleInviteCodeReaderController controller;
  final ValueChanged<SampleInviteEntities> onRead;
  final VoidCallback onMyCodeTap;

  static const double frameSize = 240;
  static const double _gap = 32;
  static const double _buttonHeight = 44;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        SampleInviteCodeCamera(
          frameSize: frameSize,
          onRead: (code) => _onCodeRead(context, code),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // As tall as what is under the frame, so the frame sits in the
              // middle, where the camera draws it.
              const SizedBox(height: _gap + _buttonHeight),
              SizedBox.square(
                dimension: frameSize,
                child:
                    BlocBuilder<
                      SampleInviteCodeReaderBloc,
                      SampleInviteCodeReaderState
                    >(
                      bloc: controller.bloc,
                      builder: (context, state) => state.isResolving
                          ? const Center(
                              key: Key('sample-invite-code-reader-resolving'),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
              ),
              const SizedBox(height: _gap),
              SizedBox(
                height: _buttonHeight,
                child: FilledButton.icon(
                  key: const Key('sample-invite-code-reader-my-code'),
                  onPressed: onMyCodeTap,
                  icon: const Icon(Icons.qr_code),
                  label: Text('sample_invite_my_code_title'.tr(context)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A code was read: resolve it. A code not taken (one is running, or it
  /// was just rejected) does nothing; a failure is an error dialog and the
  /// camera keeps reading; the invite found is reported.
  Future<void> _onCodeRead(BuildContext context, String code) async {
    final result = await controller.read(code);
    if (result == null || !context.mounted) return;
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
      return;
    }
    final invite = controller.resolved;
    if (invite != null) onRead(invite);
  }
}
