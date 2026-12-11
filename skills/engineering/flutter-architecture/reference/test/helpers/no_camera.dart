import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests have no camera. The scanner plugin answers as on a device whose
/// user denied camera access, so `MobileScanner` shows its error instead of
/// failing on a missing plugin. Tests read codes by calling the camera
/// widget's `onRead` themselves.
void denyCamera() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
    (call) async {
      switch (call.method) {
        case 'state':
          return 2; // denied
        case 'request':
          return false;
        default:
          return null;
      }
    },
  );
  for (final name in [
    'dev.steenbakker.mobile_scanner/scanner/event',
    'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
  ]) {
    messenger.setMockStreamHandler(
      EventChannel(name),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
  }
}
