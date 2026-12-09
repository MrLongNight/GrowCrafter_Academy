import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _manifestPath = 'android/app/src/main/AndroidManifest.xml';
const _dataRulesPath =
    'android/app/src/main/res/xml/data_extraction_rules.xml';
const _legacyRulesPath = 'android/app/src/main/res/xml/backup_rules.xml';

const _backupEnabled = 'android:allowBackup="true"';
const _dataRulesAttribute =
    'android:dataExtractionRules="@xml/data_extraction_rules"';
const _backupRulesAttribute = 'android:fullBackupContent="@xml/backup_rules"';
const _gameCategory = 'android:appCategory="game"';
const _landscapeOrientation = 'android:screenOrientation="sensorLandscape"';

const _savesPath = '<include domain="file" path="saves/"/>';
const _logsPath = '<include domain="file" path="logs/"/>';
const _temporarySavePath =
    '<exclude domain="file" path="saves/save.json.tmp"/>';
const _excludedLogsPath = '<exclude domain="file" path="logs/"/>';

Future<String> _readFile(String path) => File(path).readAsString();

void main() {
  test('Android backup manifest is configured', () async {
    final manifest = await _readFile(_manifestPath);

    expect(manifest, contains(_backupEnabled));
    expect(manifest, contains(_dataRulesAttribute));
    expect(manifest, contains(_backupRulesAttribute));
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
    expect(rules, contains(_savesPath));
    expect(rules, contains(_logsPath));
    expect(rules, contains(_temporarySavePath));
    expect(rules, isNot(contains(_excludedLogsPath)));
  });

  test('Legacy Android rules back up saves and logs', () async {
    final rules = await _readFile(_legacyRulesPath);

    expect(rules, contains(_savesPath));
    expect(rules, contains(_logsPath));
    expect(rules, contains(_temporarySavePath));
    expect(rules, isNot(contains(_excludedLogsPath)));
  });
}
