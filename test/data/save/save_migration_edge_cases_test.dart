import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';

void main() {
  test(
    'migrates schema v1 through v10 and preserves unknown legacy fields',
    () {
      final source = <String, Object?>{
        'schemaVersion': 1,
        'lastSeenUtc': '2026-12-30T12:00:00.000Z',
        'settings': <String, Object?>{
          'language': 'de',
          'examsEnabled': true,
          'permanentSpeedFactor': 'x2',
          'futureSetting': 'retain',
        },
        'wallet': <String, Object?>{
          'coins': 123,
          'futureWalletField': 'retain',
        },
        'room': <String, Object?>{
          'plantSlots': 3,
          'tent': null,
          'equipment': <String, Object?>{
            'lamp': <String, Object?>{'legacyBrightness': 0.75},
          },
          'futureRoomField': true,
        },
        'plants': <Object?>[
          <String, Object?>{'stage': 'flowering', 'futurePlantField': 'retain'},
        ],
        'futureRootField': <String, Object?>{'revision': 42},
      };
      final original = jsonEncode(source);

      final migrated = SaveMigrator.migrate(source);

      expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
      expect(migrated['progress'], {'xp': 0});
      expect(migrated['sim'], {
        'nowUtc': '2026-12-30T12:00:00.000Z',
        'accumulatorMicros': 0,
      });
      expect(migrated['time'], {'permanentFactor': 'x2', 'activeBoost': null});

      final room = migrated['room']! as Map<String, Object?>;
      expect(room['futureRoomField'], isTrue);
      expect(room['environment'], {
        'temperatureCelsius': 22.0,
        'relativeHumidityPercent': 55.0,
      });
      final equipment = room['equipment']! as Map<String, Object?>;
      final lamp = equipment['lamp']! as Map<String, Object?>;
      expect(lamp['id'], 'lamp');
      expect(lamp['type'], 'lamp');
      expect(lamp['tier'], 'basic');
      expect(lamp['attributes'], {'legacyBrightness': 0.75});

      final plants = migrated['plants']! as List<Object?>;
      final plant = plants.single! as Map<String, Object?>;
      expect(plant['id'], 'legacy-plant-0');
      expect(plant['stage'], 'flowering');
      expect(plant['substrateType'], 'light');
      expect(plant['slotIndex'], 0);
      expect(plant['futurePlantField'], 'retain');
      expect(plant['careStats'], {'stageStartedAtSeconds': 0});

      expect(migrated['wallet'], {
        'coins': 123,
        'futureWalletField': 'retain',
        'ledger': <Object?>[],
      });
      expect(migrated['inventory'], isEmpty);
      expect(migrated['academy'], {
        'completedUnitIds': <Object?>[],
        'completedStageIds': <Object?>[],
        'completedSeminarIds': <Object?>[],
        'understoodSectionKeys': <Object?>[],
        'unlockedCategories': <Object?>[],
        'growModeUnlocked': false,
      });
      expect(migrated['smartMonitor'], {
        'rules': <Object?>[],
        'quietHoursStartHour': 22,
        'quietHoursEndHour': 7,
        'manualCheckReminderHours': null,
      });
      expect(
        (migrated['settings']! as Map<String, Object?>)['futureSetting'],
        'retain',
      );
      expect(migrated['futureRootField'], {'revision': 42});
      expect(jsonEncode(source), original);
    },
  );

  test('migrates a v9 save with the default Smart Monitor fallback', () {
    final source = <String, Object?>{
      'schemaVersion': 9,
      'futureMetadata': <String, Object?>{'preserve': true},
    };

    final migrated = SaveMigrator.migrate(source);

    expect(migrated['schemaVersion'], 10);
    expect(migrated['smartMonitor'], {
      'rules': <Object?>[],
      'quietHoursStartHour': 22,
      'quietHoursEndHour': 7,
      'manualCheckReminderHours': null,
    });
    expect(migrated['futureMetadata'], {'preserve': true});
  });

  test(
    'GameState restores a legacy v1 save with missing optional sections',
    () {
      final now = DateTime.utc(2026, 12, 30, 12);
      final legacy = GameState.initial(nowUtc: now, rng: SeededRng(33)).toJson()
        ..['schemaVersion'] = 1
        ..remove('progress')
        ..remove('sim')
        ..remove('time')
        ..remove('inventory')
        ..remove('academy')
        ..remove('smartMonitor');

      final settings = Map<String, Object?>.from(legacy['settings']! as Map)
        ..['permanentSpeedFactor'] = 'x2';
      legacy['settings'] = settings;
      final wallet = Map<String, Object?>.from(legacy['wallet']! as Map)
        ..remove('ledger');
      legacy['wallet'] = wallet;
      final original = jsonEncode(legacy);

      final restored = GameState.fromJson(legacy);
      final restoredJson = restored.toJson();

      expect(restored.schemaVersion, SaveMigrator.currentVersion);
      expect(restoredJson['time'], {
        'permanentFactor': 'x2',
        'activeBoost': null,
      });
      expect(restoredJson['progress'], {'xp': 0});
      expect(restoredJson['wallet'], {'coins': 500, 'ledger': <Object?>[]});
      expect(restoredJson['inventory'], isEmpty);
      expect(restoredJson['academy'], {
        'completedUnitIds': <Object?>[],
        'completedStageIds': <Object?>[],
        'completedSeminarIds': <Object?>[],
        'understoodSectionKeys': <Object?>[],
        'unlockedCategories': <Object?>[],
        'growModeUnlocked': false,
      });
      expect(restoredJson['smartMonitor'], {
        'rules': <Object?>[],
        'quietHoursStartHour': 22,
        'quietHoursEndHour': 7,
        'manualCheckReminderHours': null,
      });
      expect(jsonEncode(legacy), original);
    },
  );

  test('rejects malformed and future schema versions without guessing', () {
    expect(
      () => SaveMigrator.migrate({'schemaVersion': 0}),
      throwsFormatException,
    );
    expect(
      () => SaveMigrator.migrate({'schemaVersion': '1'}),
      throwsFormatException,
    );
    expect(
      () => SaveMigrator.migrate({
        'schemaVersion': SaveMigrator.currentVersion + 1,
      }),
      throwsFormatException,
    );
  });
}
