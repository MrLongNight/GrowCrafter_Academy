import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _manifest = 'android/app/src/main/AndroidManifest.xml';
const _modernRules = 'android/app/src/main/res/xml/data_extraction_rules.xml';
const _legacyRules = 'android/app/src/main/res/xml/backup_rules.xml';

Future<String> _read(String path) => File(path).readAsString();

void main() {
  test('backup manifest is enabled', () async {
    final manifest = await _read(_manifest);

    expect(manifest.contains('allowBackup="true"'), true);
    expect(manifest.contains('dataExtractionRules'), true);
    expect(manifest.contains('fullBackupContent'), true);
  });

  test('Android game starts in landscape', () async {
    final manifest = await _read(_manifest);

    expect(manifest.contains('appCategory="game"'), true);
    expect(manifest.contains('screenOrientation="sensorLandscape"'), true);
  });

  test('Android 12+ backs up saves and logs', () async {
    final rules = await _read(_modernRules);

    expect(rules.contains('<cloud-backup>'), true);
    expect(rules.contains('<device-transfer>'), true);
    expect(rules.contains('saves/'), true);
    expect(rules.contains('logs/'), true);
    expect(rules.contains('save.json.tmp'), true);
  });

  test('legacy Android rules back up saves and logs', () async {
    final rules = await _read(_legacyRules);

    expect(rules.contains('saves/'), true);
    expect(rules.contains('logs/'), true);
    expect(rules.contains('save.json.tmp'), true);
  });
}
