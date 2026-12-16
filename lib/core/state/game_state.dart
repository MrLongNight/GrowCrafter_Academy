import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/config/economy_config.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

/// Immutable, typed snapshot of the complete MVP game state.
///
/// Persisted domains use immutable models; only not-yet-modeled feature
/// records remain deeply immutable JSON-compatible values.
final class GameState {
  /// Creates the initial game state for a new player.
  factory initial({required DateTime nowUtc, required SeededRng rng}) {
    final timestamp = nowUtc.toUtc().toIso8601String();
    return GameState.fromJson(<String, Object?>{
      'schemaVersion': SaveMigrator.currentVersion,
      'createdAtUtc': timestamp,
      'lastSeenUtc': timestamp,
      'sim': <String, Object?>{'nowUtc': timestamp, 'accumulatorMicros': 0},
      'time': <String, Object?>{'permanentFactor': 'x1', 'activeBoost': null},
      'rng': rng.toJson(),
      'settings': <String, Object?>{
        'language': 'de',
        'examsEnabled': true,
        'reminderIntervalHours': null,
        'musicVolume': GameSettings.defaultMusicVolume,
        'sfxVolume': GameSettings.defaultSfxVolume,
        'remindersEnabled': false,
      },
      'player': <String, Object?>{
        'appearance': <String, Object?>{},
        'jobId': null,
      },
      'wallet': <String, Object?>{
        'coins': startingCoins,
        'ledger': <Object?>[],
      },
      'inventory': <Object?>[],
      'unlocks': <String, Object?>{
        'courseProgress': <String, Object?>{},
        'categories': <Object?>[],
      },
      'academy': AcademyProgressState.empty.toJson(),
      'smartMonitor': SmartMonitorConfig.empty.toJson(),
      'room': <String, Object?>{
        'plantSlots': 3,
        'tent': null,
        'equipment': <String, Object?>{},
        'environment': RoomEnvironment().toJson(),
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
    final createdAtUtc = _readUtcDate(migrated['createdAtUtc'], 'createdAtUtc');
    final lastSeenUtc = _readUtcDate(migrated['lastSeenUtc'], 'lastSeenUtc');
    final rng = readJsonObject(migrated['rng'], 'rng');
    SeededRng.fromJson(rng);
    final sim = readJsonObject(migrated['sim'], 'sim');
    SimClock.fromState(sim);

    return GameState._(
      schemaVersion: SaveMigrator.currentVersion,
      createdAtUtc: createdAtUtc,
      lastSeenUtc: lastSeenUtc,
      rng: rng,
      sim: sim,
      time: TimeState.fromJson(readJsonObject(migrated['time'], 'time')),
      settings: GameSettings.fromJson(
        readJsonObject(migrated['settings'], 'settings'),
      ),
      player: PlayerState.fromJson(
        readJsonObject(migrated['player'], 'player'),
      ),
      wallet: Wallet.fromJson(readJsonObject(migrated['wallet'], 'wallet')),
      inventory: readJsonArray(migrated['inventory'], 'inventory'),
      unlocks: UnlockState.fromJson(
        readJsonObject(migrated['unlocks'], 'unlocks'),
      ),
      academyProgress: AcademyProgressState.fromJson(
        readJsonObject(migrated['academy'], 'academy'),
      ),
      smartMonitor: SmartMonitorConfig.fromJson(
        readJsonObject(migrated['smartMonitor'], 'smartMonitor'),
      ),
      room: RoomState.fromJson(readJsonObject(migrated['room'], 'room')),
      plants: _readPlants(migrated['plants']),
      harvests: readJsonArray(migrated['harvests'], 'harvests'),
      journal: readJsonArray(migrated['journal'], 'journal'),
      progress: freezeJsonObject(
        readJsonObject(migrated['progress'], 'progress'),
      ),
    );
  }

  new _({
    required this.schemaVersion,
    required this.createdAtUtc,
    required this.lastSeenUtc,
    required Map<String, Object?> rng,
    required Map<String, Object?> sim,
    required this.time,
    required this.settings,
    required this.player,
    required this.wallet,
    required List<Object?> inventory,
    required this.unlocks,
    required this.academyProgress,
    required this.smartMonitor,
    required this.room,
    required List<PlantState> plants,
    required List<Object?> harvests,
    required List<Object?> journal,
    required Map<String, Object?> progress,
  }) : rng = freezeJsonObject(rng),
       sim = freezeJsonObject(sim),
       inventory = readJsonArray(inventory, 'inventory'),
       plants = List<PlantState>.unmodifiable(plants),
       harvests = readJsonArray(harvests, 'harvests'),
       journal = readJsonArray(journal, 'journal'),
       progress = freezeJsonObject(progress) {
    _validatePlantSlots(this.plants, room.plantSlots);
  }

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
  final TimeState time;

  /// Language, exam preference and reminder settings.
  final GameSettings settings;

  /// Player appearance and selected job.
  final PlayerState player;

  /// Coin balance and future wallet metadata.
  final Wallet wallet;

  /// Purchased equipment and consumable inventory entries.
  final List<Object?> inventory;

  /// Legacy course progress and unlocked shop categories.
  final UnlockState unlocks;

  /// Versioned `AcademySkillTree` progression namespace (`D-062`).
  final AcademyProgressState academyProgress;

  /// Hardware-backed remote alarm preferences and quiet hours.
  final SmartMonitorConfig smartMonitor;

  /// Tent, equipment placement and the maximum three plant slots.
  final RoomState room;

  /// Plant records currently retained by the save.
  final List<PlantState> plants;

  /// Harvest and post-harvest records.
  final List<Object?> harvests;

  /// Grow journal records.
  final List<Object?> journal;

  /// Prepared progression fields; XP starts at zero in the MVP.
  final Map<String, Object?> progress;

  /// Returns a new immutable state with the supplied sections replaced.
  GameState copyWith({
    DateTime? lastSeenUtc,
    Map<String, Object?>? rng,
    Map<String, Object?>? sim,
    TimeState? time,
    GameSettings? settings,
    PlayerState? player,
    Wallet? wallet,
    List<Object?>? inventory,
    UnlockState? unlocks,
    AcademyProgressState? academyProgress,
    SmartMonitorConfig? smartMonitor,
    RoomState? room,
    List<PlantState>? plants,
    List<Object?>? harvests,
    List<Object?>? journal,
    Map<String, Object?>? progress,
  }) => GameState._(
    schemaVersion: schemaVersion,
    createdAtUtc: createdAtUtc,
    lastSeenUtc: lastSeenUtc ?? this.lastSeenUtc,
    rng: rng ?? this.rng,
    sim: sim ?? this.sim,
    time: time ?? this.time,
    settings: settings ?? this.settings,
    player: player ?? this.player,
    wallet: wallet ?? this.wallet,
    inventory: inventory ?? this.inventory,
    unlocks: unlocks ?? this.unlocks,
    academyProgress: academyProgress ?? this.academyProgress,
    smartMonitor: smartMonitor ?? this.smartMonitor,
    room: room ?? this.room,
    plants: plants ?? this.plants,
    harvests: harvests ?? this.harvests,
    journal: journal ?? this.journal,
    progress: progress ?? this.progress,
  );

  /// Serializes this immutable snapshot to fresh JSON-compatible collections.
  Map<String, Object?> toJson() => <String, Object?>{
    'schemaVersion': schemaVersion,
    'createdAtUtc': createdAtUtc.toIso8601String(),
    'lastSeenUtc': lastSeenUtc.toIso8601String(),
    'sim': copyJsonObject(sim),
    'time': time.toJson(),
    'rng': copyJsonObject(rng),
    'settings': settings.toJson(),
    'player': player.toJson(),
    'wallet': wallet.toJson(),
    'inventory': copyJsonArray(inventory),
    'unlocks': unlocks.toJson(),
    'academy': academyProgress.toJson(),
    'smartMonitor': smartMonitor.toJson(),
    'room': room.toJson(),
    'plants': plants.map((plant) => plant.toJson()).toList(),
    'harvests': copyJsonArray(harvests),
    'journal': copyJsonArray(journal),
    'progress': copyJsonObject(progress),
  };
}

List<PlantState> _readPlants(Object? value) {
  if (value is! List) {
    throw const FormatException('Missing or invalid plants array.');
  }
  return List<PlantState>.unmodifiable(
    value.map(
      (entry) => PlantState.fromJson(readJsonObject(entry, 'plants[]')),
    ),
  );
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

/// Ensures each persisted plant occupies a unique slot within this room.
void _validatePlantSlots(List<PlantState> plants, int plantSlots) {
  final occupiedSlots = <int>{};
  for (final plant in plants) {
    final slot = plant.slotIndex;
    if (slot == null) continue; // Legacy overflow records remain unassigned.
    if (slot >= plantSlots || !occupiedSlots.add(slot)) {
      throw ArgumentError.value(
        slot,
        'plants.slotIndex',
        'Plant slots must be unique and available in the room.',
      );
    }
  }
}
