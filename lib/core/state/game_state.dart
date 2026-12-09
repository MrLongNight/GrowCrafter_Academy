import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

/// Immutable, JSON-compatible snapshot of the complete MVP game state.
///
/// Domain sections remain typed JSON maps/lists until their owning MVP tasks
/// introduce dedicated domain models. All nested collections are deeply
/// immutable so callers cannot mutate a saved snapshot through a reference.
final class GameState {
  /// Creates the initial game state for a new player.
  factory initial({required DateTime nowUtc, required SeededRng rng}) {
    final timestamp = nowUtc.toUtc().toIso8601String();
    return GameState.fromJson(<String, Object?>{
      'schemaVersion': SaveMigrator.currentVersion,
      'createdAtUtc': timestamp,
      'lastSeenUtc': timestamp,
      'sim': <String, Object?>{
        'nowUtc': timestamp,
        'accumulatorMicros': 0,
      },
      'time': <String, Object?>{
        'permanentFactor': 'x2',
        'activeBoost': null,
      },
      'rng': rng.toJson(),
      'settings': <String, Object?>{
        'language': 'de',
        'examsEnabled': true,
        'reminderIntervalHours': null,
      },
      'player': <String, Object?>{
        'appearance': <String, Object?>{},
        'jobId': null,
      },
      'wallet': <String, Object?>{'coins': 500},
      'inventory': <Object?>[],
      'unlocks': <String, Object?>{
        'courseProgress': <String, Object?>{},
        'categories': <Object?>[],
      },
      'room': <String, Object?>{
        'plantSlots': 3,
        'tent': null,
        'equipment': <String, Object?>{},
      },
      'plants': <Object?>[],
      'harvests': <Object?>[],
      'journal': <Object?>[],
      'progress': <String, Object?>{'xp': 0},
    });
  }

  /// Restores a state, applying every required save migration first.
  factory fromJson(Map<String, Object?> json) {
    final migrated = SaveMigrator.migrate(json);
    final rawCreatedAtUtc = migrated['createdAtUtc'];
    final createdAtUtc = _readUtcDate(rawCreatedAtUtc, 'createdAtUtc');
    final rawLastSeenUtc = migrated['lastSeenUtc'];
    final lastSeenUtc = _readUtcDate(
      rawLastSeenUtc,
      'lastSeenUtc',
    );
    final rng = _readMap(migrated['rng'], 'rng');
    SeededRng.fromJson(rng);
    final sim = _readMap(migrated['sim'], 'sim');
    SimClock.fromState(sim);
    final time = _readMap(migrated['time'], 'time');
    TimeSettings.fromJson(time);

    return GameState._(
      schemaVersion: SaveMigrator.currentVersion,
      createdAtUtc: createdAtUtc,
      lastSeenUtc: lastSeenUtc,
      rng: _freezeMap(rng),
      sim: _freezeMap(sim),
      time: _freezeMap(time),
      settings: _freezeMap(_readMap(migrated['settings'], 'settings')),
      player: _freezeMap(_readMap(migrated['player'], 'player')),
      wallet: _freezeMap(_readMap(migrated['wallet'], 'wallet')),
      inventory: _freezeList(migrated['inventory'], 'inventory'),
      unlocks: _freezeMap(_readMap(migrated['unlocks'], 'unlocks')),
      room: _freezeMap(_readMap(migrated['room'], 'room')),
      plants: _freezeList(migrated['plants'], 'plants'),
      harvests: _freezeList(migrated['harvests'], 'harvests'),
      journal: _freezeList(migrated['journal'], 'journal'),
      progress: _freezeMap(_readMap(migrated['progress'], 'progress')),
    );
  }

  new _({
    required this.schemaVersion,
    required this.createdAtUtc,
    required this.lastSeenUtc,
    required this.rng,
    required this.sim,
    required this.time,
    required this.settings,
    required this.player,
    required this.wallet,
    required this.inventory,
    required this.unlocks,
    required this.room,
    required this.plants,
    required this.harvests,
    required this.journal,
    required this.progress,
  });

  /// Version of this serialized save format.
  final int schemaVersion;

  /// UTC timestamp when this save was first created.
  final DateTime createdAtUtc;

  /// UTC timestamp of the last persisted app session.
  final DateTime lastSeenUtc;

  /// Complete serializable PCG32 state, including its stream identity.
  final Map<String, Object?> rng;

  /// Persisted simulation instant and unfinished fixed-step accumulator.
  final Map<String, Object?> sim;

  /// Permanent speed factor and optional boost interval.
  final Map<String, Object?> time;

  /// Language, exam preference and reminder settings.
  final Map<String, Object?> settings;

  /// Player appearance and selected job.
  final Map<String, Object?> player;

  /// Coin balance and future wallet metadata.
  final Map<String, Object?> wallet;

  /// Purchased equipment and consumable inventory entries.
  final List<Object?> inventory;

  /// Course progress and unlocked shop categories.
  final Map<String, Object?> unlocks;

  /// Tent, equipment placement and the maximum three plant slots.
  final Map<String, Object?> room;

  /// Plant records currently retained by the save.
  final List<Object?> plants;

  /// Harvest and post-harvest records.
  final List<Object?> harvests;

  /// Grow journal records.
  final List<Object?> journal;

  /// Prepared progression fields; XP starts at zero in the MVP.
  final Map<String, Object?> progress;

  /// Serializes this immutable snapshot to fresh JSON-compatible collections.
  Map<String, Object?> toJson() => <String, Object?>{
    'schemaVersion': schemaVersion,
    'createdAtUtc': createdAtUtc.toIso8601String(),
    'lastSeenUtc': lastSeenUtc.toIso8601String(),
    'sim': _copyMap(sim),
    'time': _copyMap(time),
    'rng': _copyMap(rng),
    'settings': _copyMap(settings),
    'player': _copyMap(player),
    'wallet': _copyMap(wallet),
    'inventory': _copyList(inventory),
    'unlocks': _copyMap(unlocks),
    'room': _copyMap(room),
    'plants': _copyList(plants),
    'harvests': _copyList(harvests),
    'journal': _copyList(journal),
    'progress': _copyMap(progress),
  };
}

DateTime _readUtcDate(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Missing or invalid $field timestamp.');
  }
  try {
    return DateTime.parse(value).toUtc();
  } on FormatException {
    throw FormatException('Missing or invalid $field timestamp.');
  }
}

Map<String, Object?> _readMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Missing or invalid $field object.');
  }
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException('Invalid key in $field object.');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

Map<String, Object?> _freezeMap(Map<String, Object?> value) =>
    Map<String, Object?>.unmodifiable({
      for (final entry in value.entries) entry.key: _freezeValue(entry.value),
    });

List<Object?> _freezeList(Object? value, String field) {
  if (value is! List) {
    throw FormatException('Missing or invalid $field array.');
  }
  return List<Object?>.unmodifiable(value.map(_freezeValue));
}

Object? _freezeValue(Object? value) {
  if (value is Map) {
    final copy = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw const FormatException('JSON object keys must be strings.');
      }
      copy[entry.key as String] = _freezeValue(entry.value);
    }
    return Map<String, Object?>.unmodifiable(copy);
  }
  if (value is List) {
    return List<Object?>.unmodifiable(value.map(_freezeValue));
  }
  if (value == null || value is String || value is bool || value is int) {
    return value;
  }
  if (value is double && value.isFinite) {
    return value;
  }
  throw const FormatException('Save contains a non-JSON value.');
}

Map<String, Object?> _copyMap(Map<String, Object?> value) => <String, Object?>{
  for (final entry in value.entries) entry.key: _copyValue(entry.value),
};

List<Object?> _copyList(List<Object?> value) => value.map(_copyValue).toList();

Object? _copyValue(Object? value) {
  if (value is Map) {
    return <String, Object?>{
      for (final entry in value.entries)
        entry.key as String: _copyValue(entry.value),
    };
  }
  if (value is List) {
    return value.map(_copyValue).toList();
  }
  return value;
}
