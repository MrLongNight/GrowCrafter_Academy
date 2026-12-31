import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  group('GameState', () {
    test('creates an initial state with MVP defaults', () {
      final state = GameState.initial(
        nowUtc: DateTime.parse('2026-12-07T12:00:00+02:00'),
        rng: SeededRng(42),
      );

      expect(state.schemaVersion, SaveMigrator.currentVersion);
      expect(state.createdAtUtc, DateTime.utc(2026, 12, 7, 10));
      expect(state.lastSeenUtc, state.createdAtUtc);
      expect(state.settings.language, 'de');
      expect(state.settings.examsEnabled, isTrue);
      expect(
        state.settings.toJson().containsKey('permanentSpeedFactor'),
        isFalse,
      );
      expect(state.time.permanentFactor, SpeedFactor.x1);
      expect(state.time.activeBoost, isNull);
      expect(state.sim['nowUtc'], state.createdAtUtc.toIso8601String());
      expect(state.sim['accumulatorMicros'], 0);
      expect(state.wallet.coins, 500);
      expect(state.wallet.ledger, isEmpty);
      expect(state.time.permanentFactor, SpeedFactor.x1);
      expect(state.sim['nowUtc'], state.lastSeenUtc.toIso8601String());
      expect(state.room.plantSlots, 3);
      expect(state.progress['xp'], 0);
      expect(state.inventory, isEmpty);
      expect(state.plants, isEmpty);
    });

    test('JSON round-trip preserves every save section', () {
      final original = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(123),
      );
      final json = original.toJson();
      json['settings'] = <String, Object?>{
        'language': 'en',
        'examsEnabled': false,
        'reminderIntervalHours': 24,
        'musicVolume': GameSettings.defaultMusicVolume,
        'sfxVolume': GameSettings.defaultSfxVolume,
        'remindersEnabled': false,
        'themePreference': 'system',
      };
      json['time'] = <String, Object?>{
        'permanentFactor': 'x1',
        'activeBoost': null,
      };
      json['player'] = <String, Object?>{
        'appearance': <String, Object?>{'hair': 'short'},
        'jobId': 'warehouse',
      };
      json['inventory'] = <Object?>[
        <String, Object?>{'itemId': 'tent', 'quantity': 1},
      ];
      json['plants'] = <Object?>[
        <String, Object?>{
          'id': 'plant-1',
          'strainId': 'legacy_unknown',
          'phenotype': <String, Object?>{},
          'stage': 'seedling',
          'ageSimSeconds': 0,
          'size': 0.0,
          'moisture': 50.0,
          'nutrients': 50.0,
          'health': 100.0,
          'stress': 0.0,
          'potSizeLiters': 1.0,
          'rootHealth': 100.0,
          'substratePh': 6.5,
          'substrateType': 'light',
          'growingMedium': 'soil',
          'slotIndex': 0,
          'careStats': <String, Object?>{},
        },
      ];
      json['harvests'] = <Object?>[
        <String, Object?>{'id': 'harvest-1', 'dryWeightGrams': 12.5},
      ];
      json['journal'] = <Object?>[
        <String, Object?>{'atUtc': '2026-12-07T12:00:00.000Z'},
      ];

      final restored = GameState.fromJson(json);

      expect(restored.toJson(), json);
    });

    test('rejects duplicate or unavailable occupied plant slots', () {
      final json = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(31),
      ).toJson();
      Map<String, Object?> plant(String id, int slot) => {
        'id': id,
        'strainId': 'legacy_unknown',
        'phenotype': <String, Object?>{},
        'stage': 'seedling',
        'ageSimSeconds': 0,
        'size': 0.0,
        'moisture': 50.0,
        'nutrients': 50.0,
        'health': 100.0,
        'stress': 0.0,
        'potSizeLiters': 1.0,
        'slotIndex': slot,
        'careStats': <String, Object?>{},
      };
      json['plants'] = [plant('plant-1', 0), plant('plant-2', 0)];
      expect(() => GameState.fromJson(json), throwsArgumentError);

      json['room'] = <String, Object?>{
        ...(json['room']! as Map<String, Object?>),
        'plantSlots': 0,
      };
      json['plants'] = [plant('plant-1', 0)];
      expect(() => GameState.fromJson(json), throwsArgumentError);
    });

    test('normalizes timestamps to UTC when loading', () {
      final json = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(1),
      ).toJson();
      json['createdAtUtc'] = '2026-12-07T14:00:00+02:00';
      json['lastSeenUtc'] = '2026-12-07T15:00:00+02:00';

      final state = GameState.fromJson(json);

      expect(state.createdAtUtc, DateTime.utc(2026, 12, 7, 12));
      expect(state.lastSeenUtc, DateTime.utc(2026, 12, 7, 13));
      expect(state.createdAtUtc.isUtc, isTrue);
    });

    test('deeply freezes nested state collections', () {
      final state = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(2),
      );

      expect(
        () => state.settings.additionalFields['future'] = true,
        throwsUnsupportedError,
      );
      final appearance = state.player.appearance;
      expect(
        () => appearance.addAll(<String, Object?>{'hair': 'long'}),
        throwsUnsupportedError,
      );
      expect(() => state.inventory.add('item'), throwsUnsupportedError);
    });

    test('toJson returns independent mutable collections', () {
      final state = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(3),
      );

      final json = state.toJson();
      (json['settings']! as Map<String, Object?>)['language'] = 'en';

      expect(state.settings.language, 'de');
    });

    test('tolerates unknown top-level fields', () {
      final json = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(4),
      ).toJson();
      json['futureOptionalField'] = <String, Object?>{'enabled': true};

      expect(
        GameState.fromJson(json).schemaVersion,
        SaveMigrator.currentVersion,
      );
    });

    test('rejects malformed timestamps and random state', () {
      final valid = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 7),
        rng: SeededRng(5),
      ).toJson();
      final invalidTimestamp = Map<String, Object?>.from(valid);
      invalidTimestamp['createdAtUtc'] = 'not-a-date';

      expect(() => GameState.fromJson(invalidTimestamp), throwsFormatException);
      final invalidRng = Map<String, Object?>.from(valid);
      invalidRng['rng'] = <String, Object?>{};
      expect(() => GameState.fromJson(invalidRng), throwsFormatException);
    });

    test('loads the frozen v1 JSON fixture and migrates it to v8', () async {
      final fixture = await File('test/fixtures/save/v1.json').readAsString();
      final source = jsonDecode(fixture) as Map<String, Object?>;

      final migrated = SaveMigrator.migrate(source);
      final state = GameState.fromJson(source);

      expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
      expect(migrated['progress'], <String, Object?>{'xp': 0});
      expect(state.schemaVersion, SaveMigrator.currentVersion);
      expect(state.progress['xp'], 0);
      expect(state.wallet.coins, 500);
    });

    test('migrates the frozen v3 fixture to typed schema v8', () async {
      final fixture = await File('test/fixtures/save/v3.json').readAsString();
      final source = jsonDecode(fixture) as Map<String, Object?>;

      final state = GameState.fromJson(source);

      expect(state.schemaVersion, SaveMigrator.currentVersion);
      expect(state.plants, hasLength(1));
      expect(state.plants.single.id, 'plant-old');
      expect(state.plants.single.strainId, 'legacy_unknown');
      expect(state.plants.single.stage.name, 'seedling');
      expect(state.plants.single.health, 100);
      expect(state.room.equipment.items['lamp']?.tier, 'basic');
      expect(state.room.equipment.items['lamp']?.attributes['enabled'], true);
      expect(state.room.environment.temperatureCelsius, 22);
      expect(state.room.environment.relativeHumidityPercent, 55);
      expect(state.plants.single.substrateType.name, 'light');
      expect(state.plants.single.slotIndex, 0);
    });

    test(
      'migrates the frozen v4 fixture with a default substrate type',
      () async {
        final fixture = await File('test/fixtures/save/v4.json').readAsString();
        final source = jsonDecode(fixture) as Map<String, Object?>;

        final state = GameState.fromJson(source);

        expect(state.schemaVersion, SaveMigrator.currentVersion);
        expect(state.plants.single.id, 'plant-v4');
        expect(state.plants.single.substrateType.name, 'light');
      },
    );

    test('migrates the frozen v5 fixture with a stable plant slot', () async {
      final fixture = await File('test/fixtures/save/v5.json').readAsString();
      final source = jsonDecode(fixture) as Map<String, Object?>;

      final state = GameState.fromJson(source);

      expect(state.schemaVersion, SaveMigrator.currentVersion);
      expect(state.plants.single.id, 'plant-v4');
      expect(state.plants.single.substrateType.name, 'light');
      expect(state.plants.single.slotIndex, 0);
    });

    test(
      'migrates the frozen v6 fixture with an empty wallet ledger',
      () async {
        final fixture = await File('test/fixtures/save/v6.json').readAsString();
        final source = jsonDecode(fixture) as Map<String, Object?>;
        final sourceWallet = source['wallet']! as Map<String, Object?>;

        expect(sourceWallet.containsKey('ledger'), isFalse);

        final migrated = SaveMigrator.migrate(source);
        final state = GameState.fromJson(source);
        final migratedWallet = migrated['wallet']! as Map<String, Object?>;

        expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
        expect(migratedWallet['ledger'], <Object?>[]);
        expect(state.schemaVersion, SaveMigrator.currentVersion);
        expect(state.wallet.coins, 500);
        expect(state.wallet.ledger, isEmpty);
        expect(sourceWallet.containsKey('ledger'), isFalse);
      },
    );

    test('rejects a save created by a newer app version', () {
      expect(
        () => SaveMigrator.migrate(<String, Object?>{'schemaVersion': 99}),
        throwsFormatException,
      );
    });

    test('does not mutate the source map during migration', () {
      final source = <String, Object?>{
        'schemaVersion': 1,
        'unknown': 'keep',
        'room': {'equipment': <String, Object?>{}},
        'plants': <Object?>[],
      };

      final migrated = SaveMigrator.migrate(source);

      expect(source, <String, Object?>{
        'schemaVersion': 1,
        'unknown': 'keep',
        'room': {'equipment': <String, Object?>{}},
        'plants': <Object?>[],
      });
      expect(migrated['unknown'], 'keep');
      expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
    });
  });
}
