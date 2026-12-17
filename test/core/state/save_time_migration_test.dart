import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';

void main() {
  test('initial state persists the simulation clock and time settings', () {
    final now = DateTime.utc(2026, 12, 9, 8, 30);
    final state = GameState.initial(nowUtc: now, rng: SeededRng(42)).toJson();

    expect(state['schemaVersion'], SaveMigrator.currentVersion);
    expect(state['sim'], <String, Object?>{
      'nowUtc': now.toIso8601String(),
      'accumulatorMicros': 0,
    });
    expect(state['time'], <String, Object?>{
      'permanentFactor': 'x1',
      'activeBoost': null,
    });
    expect(
      (state['settings']! as Map<String, Object?>).containsKey(
        'permanentSpeedFactor',
      ),
      isFalse,
    );
  });

  test('migrates the frozen v2 fixture and preserves its progress', () async {
    final fixture = await File('test/fixtures/save/v2.json').readAsString();
    final source = jsonDecode(fixture) as Map<String, Object?>;

    final migrated = SaveMigrator.migrate(source);
    final state = GameState.fromJson(source);

    expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
    expect(migrated['sim'], <String, Object?>{
      'nowUtc': source['lastSeenUtc'],
      'accumulatorMicros': 0,
    });
    expect(migrated['time'], <String, Object?>{
      'permanentFactor': 'x2',
      'activeBoost': null,
    });
    expect(
      (migrated['settings']! as Map<String, Object?>).containsKey(
        'permanentSpeedFactor',
      ),
      isFalse,
    );
    expect(state.schemaVersion, SaveMigrator.currentVersion);
    expect(state.progress['xp'], 17);
    expect(state.toJson()['sim'], migrated['sim']);
  });
  test('migrates v7 inventory entries to schema v8 without data loss', () {
    final source =
        GameState.initial(
            nowUtc: DateTime.utc(2026, 12, 13),
            rng: SeededRng(42),
          ).toJson()
          ..['schemaVersion'] = 7
          ..['inventory'] = [
            {'itemId': 'substrate_mix', 'quantity': 2, 'remainingUnits': 35.5},
          ];

    final migrated = SaveMigrator.migrate(source);

    expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
    expect(migrated['inventory'], [
      {'itemId': 'substrate_mix', 'quantity': 2, 'remainingUnits': 35.5},
    ]);
  });

  test('defaults a legacy save without a speed factor to x1', () async {
    final fixture = await File('test/fixtures/save/v2.json').readAsString();
    final source = jsonDecode(fixture) as Map<String, Object?>;
    final settings = Map<String, Object?>.from(
      source['settings']! as Map<String, Object?>,
    )..remove('permanentSpeedFactor');
    source['settings'] = settings;

    final state = GameState.fromJson(source);

    expect(state.time.permanentFactor.name, 'x1');
  });
}
