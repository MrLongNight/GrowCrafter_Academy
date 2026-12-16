import 'package:growcrafter_academy/core/config/plant_config.dart';

/// Applies ordered migrations to persisted game-state JSON.
///
/// Migrations copy their input and never mutate the caller's map. Unknown
/// fields are retained so newer optional metadata can survive older readers.
abstract final class SaveMigrator {
  /// Latest supported game-state schema version.
  static const int currentVersion = 10;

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
        case 3:
          result = _migrateV3ToV4(result);
        case 4:
          result = _migrateV4ToV5(result);
        case 5:
          result = _migrateV5ToV6(result);
        case 6:
          result = _migrateV6ToV7(result);
        case 7:
          result = _migrateV7ToV8(result);
        case 8:
          result = _migrateV8ToV9(result);
        case 9:
          result = _migrateV9ToV10(result);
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

Map<String, Object?> _migrateV3ToV4(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  final rawRoom = source['room'];
  if (rawRoom is! Map) {
    throw const FormatException('Invalid room object in schema v3 save.');
  }
  final room = <String, Object?>{};
  for (final entry in rawRoom.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid room object key.');
    }
    room[entry.key as String] = entry.value;
  }

  final rawEquipment = room['equipment'];
  if (rawEquipment is! Map) {
    throw const FormatException('Invalid room.equipment object.');
  }
  final equipment = <String, Object?>{};
  for (final entry in rawEquipment.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid equipment identifier.');
    }
    final id = entry.key as String;
    if (entry.value is Map &&
        (entry.value as Map).containsKey('id') &&
        (entry.value as Map).containsKey('type') &&
        (entry.value as Map).containsKey('tier')) {
      equipment[id] = entry.value;
    } else {
      final attributes = <String, Object?>{};
      if (entry.value is Map) {
        for (final attribute in (entry.value as Map).entries) {
          if (attribute.key is! String) {
            throw const FormatException('Invalid equipment attribute key.');
          }
          attributes[attribute.key as String] = attribute.value;
        }
      } else if (entry.value != null) {
        attributes['legacyValue'] = entry.value;
      }
      equipment[id] = <String, Object?>{
        'id': id,
        'type': id,
        'tier': 'basic',
        'attributes': attributes,
      };
    }
  }
  room['equipment'] = equipment;
  room.putIfAbsent(
    'environment',
    () => <String, Object?>{
      'temperatureCelsius': 22.0,
      'relativeHumidityPercent': 55.0,
    },
  );
  result['room'] = room;

  final rawPlants = source['plants'];
  if (rawPlants is! List) {
    throw const FormatException('Invalid plants array in schema v3 save.');
  }
  result['plants'] = [
    for (var index = 0; index < rawPlants.length; index++)
      _migrateLegacyPlant(rawPlants[index], index),
  ];
  result['schemaVersion'] = 4;
  return result;
}

Map<String, Object?> _migrateLegacyPlant(Object? rawPlant, int index) {
  if (rawPlant is! Map) {
    throw const FormatException('Invalid plant record in schema v3 save.');
  }
  final plant = <String, Object?>{};
  for (final entry in rawPlant.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid plant record key.');
    }
    plant[entry.key as String] = entry.value;
  }
  final stage = plant['stage'];
  const stages = {
    'seed',
    'germination',
    'seedling',
    'vegetative',
    'preflower',
    'flowering',
    'ripe',
  };
  plant
    ..putIfAbsent('id', () => 'legacy-plant-$index')
    ..putIfAbsent('strainId', () => 'legacy_unknown')
    ..putIfAbsent('phenotype', () => <String, Object?>{})
    ..['stage'] = stage is String && stages.contains(stage) ? stage : 'seed'
    ..putIfAbsent('ageSimSeconds', () => 0)
    ..putIfAbsent('size', () => 0.0)
    ..putIfAbsent('moisture', () => 50.0)
    ..putIfAbsent('nutrients', () => 50.0)
    ..putIfAbsent('health', () => 100.0)
    ..putIfAbsent('stress', () => 0.0)
    ..putIfAbsent('potSizeLiters', () => 1.0)
    ..putIfAbsent('careStats', () => <String, Object?>{});
  return plant;
}

Map<String, Object?> _migrateV4ToV5(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  final rawPlants = source['plants'];
  if (rawPlants is! List) {
    throw const FormatException('Invalid plants array in schema v4 save.');
  }
  result['plants'] = [
    for (final rawPlant in rawPlants) _migrateV4Plant(rawPlant),
  ];
  result['schemaVersion'] = 5;
  return result;
}

Map<String, Object?> _migrateV4Plant(Object? rawPlant) {
  if (rawPlant is! Map) {
    throw const FormatException('Invalid plant record in schema v4 save.');
  }
  final plant = <String, Object?>{};
  for (final entry in rawPlant.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid plant record key.');
    }
    plant[entry.key as String] = entry.value;
  }
  plant.putIfAbsent('substrateType', () => 'light');
  return plant;
}

Map<String, Object?> _migrateV5ToV6(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  final rawPlants = source['plants'];
  if (rawPlants is! List) {
    throw const FormatException('Invalid plants array in schema v5 save.');
  }
  result['plants'] = [
    for (var index = 0; index < rawPlants.length; index++)
      _migrateV5Plant(rawPlants[index], index),
  ];
  result['schemaVersion'] = 6;
  return result;
}

Map<String, Object?> _migrateV5Plant(Object? rawPlant, int index) {
  if (rawPlant is! Map) {
    throw const FormatException('Invalid plant record in schema v5 save.');
  }
  final plant = <String, Object?>{};
  for (final entry in rawPlant.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid plant record key.');
    }
    plant[entry.key as String] = entry.value;
  }
  final rawCareStats = plant['careStats'];
  final careStats =
      (rawCareStats is Map
            ? Map<String, Object?>.from(rawCareStats)
            : <String, Object?>{})
        ..putIfAbsent(
          'stageStartedAtSeconds',
          () => plant['ageSimSeconds'] is int ? plant['ageSimSeconds'] : 0,
        );
  return <String, Object?>{...plant}
    ..putIfAbsent('slotIndex', () => index < plantSlotCount ? index : null)
    ..['careStats'] = careStats;
}

Map<String, Object?> _migrateV6ToV7(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  if (!source.containsKey('wallet')) {
    result['schemaVersion'] = 7;
    return result;
  }
  final rawWallet = source['wallet'];
  if (rawWallet is! Map) {
    throw const FormatException('Invalid wallet object in schema v6 save.');
  }
  final wallet = <String, Object?>{};
  for (final entry in rawWallet.entries) {
    if (entry.key is! String) {
      throw const FormatException('Invalid wallet object key.');
    }
    wallet[entry.key as String] = entry.value;
  }
  wallet.putIfAbsent('ledger', () => <Object?>[]);
  result['wallet'] = wallet;
  result['schemaVersion'] = 7;
  return result;
}

Map<String, Object?> _migrateV7ToV8(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  if (!source.containsKey('inventory')) {
    result['inventory'] = <Object?>[];
  } else {
    final inventory = source['inventory'];
    if (inventory is! List) {
      throw const FormatException('Invalid inventory array in schema v7 save.');
    }
    // Preserve all legacy records; v8 defines the itemId/quantity contract.
    result['inventory'] = List<Object?>.from(inventory);
  }
  result['schemaVersion'] = 8;
  return result;
}

Map<String, Object?> _migrateV8ToV9(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  if (!source.containsKey('academy')) {
    result['academy'] = <String, Object?>{
      'completedUnitIds': <Object?>[],
      'completedStageIds': <Object?>[],
      'completedSeminarIds': <Object?>[],
      'understoodSectionKeys': <Object?>[],
      'unlockedCategories': <Object?>[],
      'growModeUnlocked': false,
    };
  } else if (source['academy'] is! Map) {
    throw const FormatException('Invalid academy object in schema v8 save.');
  }
  result['schemaVersion'] = 9;
  return result;
}


Map<String, Object?> _migrateV9ToV10(Map<String, Object?> source) {
  final result = Map<String, Object?>.from(source);
  final rawMonitor = source['smartMonitor'];
  if (rawMonitor == null) {
    result['smartMonitor'] = <String, Object?>{
      'rules': <Object?>[],
      'quietHoursStartHour': 22,
      'quietHoursEndHour': 7,
      'manualCheckReminderHours': null,
    };
  } else if (rawMonitor is! Map) {
    throw const FormatException(
      'Invalid smart monitor object in schema v9 save.',
    );
  }
  result['schemaVersion'] = 10;
  return result;
}
