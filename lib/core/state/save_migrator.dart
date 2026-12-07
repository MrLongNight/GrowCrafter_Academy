/// Applies ordered migrations to persisted game-state JSON.
///
/// Migrations copy their input and never mutate the caller's map. Unknown
/// fields are retained so newer optional metadata can survive older readers.
abstract final class SaveMigrator {
  /// Latest supported game-state schema version.
  static const int currentVersion = 2;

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
}
