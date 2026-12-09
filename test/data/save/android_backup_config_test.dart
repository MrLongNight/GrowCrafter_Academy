import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Future<String> _read(String path) => File(path).readAsString();

void main() {
  test('Android backup manifest is configured', () async {
    final manifest = await _read(
      'android/app/src/main/AndroidManifest.xml',
    );

    expect(manifest.contains('android:allowBackup="true"'), isTrue);
    expect(
      manifest.contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      isTrue,
    );
    expect(
      manifest.contains('android:fullBackupContent="@xml/backup_rules"'),
      isTrue,
    );
  });

  test('Android game starts in landscape', () async {
    final manifest = await _read(
      'android/app/src/main/AndroidManifest.xml',
    );

    expect(manifest.contains('android:appCategory="game"'), isTrue);
    expect(
      manifest.contains('android:screenOrientation="sensorLandscape"'),
      isTrue,
    );
  });

  test('Android 12+ backs up saves and logs', () async {
    final rules = await _read(
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    );

    expect(rules.contains('<cloud-backup>'), isTrue);
    expect(rules.contains('<device-transfer>'), isTrue);
    expect(rules.contains('<include domain="file" path="saves/"/>'), isTrue);
    expect(rules.contains('<include domain="file" path="logs/"/>'), isTrue);
    expect(
      rules.contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
      isTrue,
    );
    expect(
      rules.contains('<exclude domain="file" path="logs/"/>'),
      isFalse,
    );
  });

  test('Legacy Android rules back up saves and logs', () async {
    final rules = await _read(
      'android/app/src/main/res/xml/backup_rules.xml',
    );

    expect(rules.contains('<include domain="file" path="saves/"/>'), isTrue);
    expect(rules.contains('<include domain="file" path="logs/"/>'), isTrue);
    expect(
      rules.contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
      isTrue,
    );
    expect(
      rules.contains('<exclude domain="file" path="logs/"/>'),
      isFalse,
    );
  });
}
