import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (screenshotName, screenshotBytes, [args]) async {
      final safeName = screenshotName.replaceAll(
        RegExp('[^A-Za-z0-9_/-]'),
        '_',
      );
      final file = File('build/android_e2e/screenshots/$safeName.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(screenshotBytes, flush: true);
      return true;
    },
  );
}
