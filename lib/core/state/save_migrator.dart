/// Applies ordered migrations to persisted game-state JSON.
///
/// Migrations copy their input and never mutate the caller's map. Unknown
/// fields are retained so newer optional metadata can survive older readers.
abstract final class SaveMigrator {
  /// Latest supported game-state schema version.
  static const int currentVersion = 3;

  /// Applies migrations until [currentVersion] is reached.
  static Map<String, Object?> migrate(Map<String, Object?> source) {
    final sourceVersion = source['schemaVersion'];
    if (sourceVersion is! int || sourceVersion < 1) {
      throw const FormatException('Invalid save schema version.');
    }
    if (sourceVersion > currentVersion) {
      throw FormatException(
        'Save schema $sourceVersion is newer than supported schema '
        '$currentVersion.',
      );
    }

    var result = Map<String, Object?>.from(source);
    var version = sourceVersion;
    while (version < currentVersion) {
      switch (version) {
        case 1:
          result = _migrateV1ToV2(result);
        case 2:
          result = _migrateV2ToV3(result);
        default:
          throw FormatException(
            'No migration exists for save schema $version.',
          );
      }
      version = result['schemaVersion']! as int;
    }
    return result;
  }

  static Map<String, Object?> _migrateV1ToV2(Map<String, Object?> source) {
    return Map<String, Object?>.from(source)
      ..putIfAbsent('progress', () => <String, Object?>{'xp': 0})
      ..['schemaVersion'] = 2;
  }

  static Map<String, Object?> _migrateV2ToV3(Map<String, Object?> source) {
    final result = Map<String, Object?>.from(source);
    final rawSettings = source['settings'];
    final settings = <String, Object?>{};
    if (rawSettings is Map) {
      for (final entry in rawSettings.entries) {
        if (entry.key is! String) {
          throw const FormatException('Invalid settings object key.');
        }
        settings[entry.key as String] = entry.value;
      }
    } else if (rawSettings != null) {
      throw const FormatException('Invalid settings object.');
    }
    final permanentFactor = settings.remove('permanentSpeedFactor') ?? 'x1';

    result['settings'] = settings;
    result
      ..putIfAbsent(
        'sim',
        () => <String, Object?>{
          'nowUtc': source['lastSeenUtc'],
          'accumulatorMicros': 0,
        },
      )
      ..putIfAbsent(
        'time',
        () => <String, Object?>{
          'permanentFactor': permanentFactor,
          'activeBoost': null,
        },
      );
    result['schemaVersion'] = 3;
    return result;
  }
}
