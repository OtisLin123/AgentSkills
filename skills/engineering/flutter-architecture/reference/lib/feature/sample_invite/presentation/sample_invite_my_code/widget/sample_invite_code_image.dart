import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Leaf widget: [data] drawn as a QR code, [size] wide and high. Tests read
/// [data] to see which code is shown.
class SampleInviteCodeImage extends StatelessWidget {
  const SampleInviteCodeImage({
    super.key,
    required this.data,
    required this.size,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return QrImageView(data: data, size: size, padding: EdgeInsets.zero);
  }
}
