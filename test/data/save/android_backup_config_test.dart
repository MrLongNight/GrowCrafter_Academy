import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _manifestPath = 'android/app/src/main/AndroidManifest.xml';
const _dataRulesPath =
    'android/app/src/main/res/xml/data_extraction_rules.xml';
const _legacyRulesPath = 'android/app/src/main/res/xml/backup_rules.xml';
const _backupAttribute = 'android:fullBackupContent="@xml/backup_rules"';
const _gameCategory = 'android:appCategory="game"';
const _landscapeOrientation = 'android:screenOrientation="sensorLandscape"';

Future<String> _readFile(String path) => File(path).readAsString();

void main() {
  test('Android backup manifest is configured', () async {
    final manifest = await _readFile(_manifestPath);

    expect(manifest, contains('android:allowBackup="true"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains(_backupAttribute));
  });

  test('Android game starts in landscape', () async {
    final manifest = await _readFile(_manifestPath);

    expect(manifest, contains(_gameCategory));
    expect(manifest, contains(_landscapeOrientation));
  });

  test('Android 12+ backs up saves and logs', () async {
    final rules = await _readFile(_dataRulesPath);

    expect(rules, contains('<cloud-backup>'));
    expect(rules, contains('<device-transfer>'));
    expect(rules, contains('<include domain="file" path="saves/"/>'));
    expect(rules, contains('<include domain="file" path="logs/"/>'));
    expect(
      rules,
      contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
    );
    expect(rules, isNot(contains('<exclude domain="file" path="logs/"/>')));
  });

  test('Legacy Android rules back up saves and logs', () async {
    final rules = await _readFile(_legacyRulesPath);

    expect(rules, contains('<include domain="file" path="saves/"/>'));
    expect(rules, contains('<include domain="file" path="logs/"/>'));
    expect(
      rules,
      contains('<exclude domain="file" path="saves/save.json.tmp"/>'),
    );
    expect(rules, isNot(contains('<exclude domain="file" path="logs/"/>')));
  });
}
