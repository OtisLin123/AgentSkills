import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Leaf widget: the camera preview, full bleed, with a square frame of
/// [frameSize] in the middle; it reports the text of every QR code it reads
/// through [onRead], many times a second while a code is in view. Without a
/// camera, or with access to it denied, it says so instead.
///
/// The only widget that touches the scanner plugin, which keeps its own
/// platform controller (R-CTRL-8's exception for plugin widgets), so
/// everything else is tested without a camera: tests call [onRead]
/// themselves.
class SampleInviteCodeCamera extends StatelessWidget {
  const SampleInviteCodeCamera({
    super.key,
    required this.frameSize,
    required this.onRead,
  });

  final double frameSize;
  final ValueChanged<String> onRead;

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      onDetect: _onDetect,
      // The frame shows only over a live preview.
      overlayBuilder: (context, constraints) => Center(
        child: SizedBox.square(
          dimension: frameSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      errorBuilder: (context, error) => ColoredBox(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              error.errorCode == MobileScannerErrorCode.permissionDenied
                  ? 'sample_invite_code_reader_camera_denied'.tr(context)
                  : 'sample_invite_code_reader_camera_unavailable'.tr(context),
              key: const Key('sample-invite-code-camera-message'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final text = barcode.rawValue;
      if (barcode.format == BarcodeFormat.qrCode &&
          text != null &&
          text.isNotEmpty) {
        onRead(text);
        return;
      }
    }
  }
}
