import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AndroidManifest configures opt-in notifications and boot restore', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest.contains('android.permission.POST_NOTIFICATIONS'), isTrue);
    expect(
      manifest.contains('android.permission.RECEIVE_BOOT_COMPLETED'),
      isTrue,
    );
    expect(
      manifest.contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      ),
      isTrue,
    );
    expect(
      manifest.contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver',
      ),
      isTrue,
    );
    expect(manifest.contains('android.intent.action.BOOT_COMPLETED'), isTrue);
  });

  test('build.gradle.kts enables core library desugaring for reminders', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    expect(gradle.contains('isCoreLibraryDesugaringEnabled = true'), isTrue);
    expect(gradle.contains('com.android.tools:desugar_jdk_libs'), isTrue);
  });
}
