import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manifest enables Android Auto Backup with both rule sets', () async {
    final manifest = await File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsString();

    expect(manifest, contains('android:allowBackup="true"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(
      manifest,
      contains('android:fullBackupContent="@xml/backup_rules"'),
    );
  });

  test('Android app requests landscape orientation as a game', () async {
    final manifest = await File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsString();

    expect(manifest, contains('android:appCategory="game"'));
    expect(manifest, contains('android:screenOrientation="sensorLandscape"'));
  });

  test(
    'Android 12+ rules include saves and logs, excluding temp data',
    () async {
      final rules = await File(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      ).readAsString();

      expect(rules, contains('<cloud-backup>'));
      expect(rules, contains('<device-transfer>'));
      expect(rules, contains('<include domain="file" path="saves/"/>'));
      expect(rules, contains('<include domain="file" path="logs/"/>'));
      expect(
        rules,
        contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
      );
      expect(
        rules,
        isNot(contains('<exclude domain="file" path="logs/"/>')),
      );
    },
  );

  test(
    'legacy Android rules include saves and logs, excluding temp data',
    () async {
      final rules = await File(
        'android/app/src/main/res/xml/backup_rules.xml',
      ).readAsString();

      expect(rules, contains('<include domain="file" path="saves/"/>'));
      expect(rules, contains('<include domain="file" path="logs/"/>'));
      expect(
        rules,
        contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
      );
      expect(
        rules,
        isNot(contains('<exclude domain="file" path="logs/"/>')),
      );
    },
  );
}
