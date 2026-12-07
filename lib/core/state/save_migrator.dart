/// Applies ordered migrations to persisted game-state JSON.
///
/// Migrations copy their input and never mutate the caller's map. Unknown
/// fields are retained so newer optional metadata can survive older readers.
abstract final class SaveMigrator {
  /// Latest supported game-state schema version.
  static const int currentVersion = 2;

  /// Applies migrations until [currentSaveSchemaVersion] is reached.
  static Map<String, Object?> migrate(Map<String, Object?> source) {
    final version = source['schemaVersion'];
    if (version is! int || version < 1) {
      throw const FormatException('Invalid save schema version.');
    }
    if (version > currentSaveSchemaVersion) {
      throw FormatException(
        'Save schema $version is newer than supported schema '
        '$currentSaveSchemaVersion.',
      );
    }

    var result = Map<String, Object?>.from(source);
    var currentVersion = version;
    while (currentVersion < currentSaveSchemaVersion) {
      switch (currentVersion) {
        case 1:
          result = _migrateV1ToV2(result);
        default:
          throw FormatException(
            'No migration exists for save schema $currentVersion.',
          );
      }
      currentVersion = result['schemaVersion']! as int;
    }
    return result;
  }

  static Map<String, Object?> _migrateV1ToV2(
    Map<String, Object?> source,
  ) {
    final migrated = Map<String, Object?>.from(source);
    migrated.putIfAbsent('progress', () => <String, Object?>{'xp': 0});
    migrated['schemaVersion'] = 2;
    return migrated;
  }
}
