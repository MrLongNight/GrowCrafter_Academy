import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';

void main() {
  test('v9 save gains default Smart Monitor settings without data loss', () {
    final v9 = <String, Object?>{
      'schemaVersion': 9,
      'createdAtUtc': '2026-12-16T12:00:00.000Z',
      'lastSeenUtc': '2026-12-16T12:30:00.000Z',
      'existingDomain': <String, Object?>{'retained': true},
    };

    final migrated = SaveMigrator.migrate(v9);

    expect(migrated['schemaVersion'], 10);
    expect(
      migrated['smartMonitor'],
      {
        'rules': <Object?>[],
        'quietHoursStartHour': 22,
        'quietHoursEndHour': 7,
        'manualCheckReminderHours': null,
      },
    );
    expect(migrated['existingDomain'], v9['existingDomain']);
    expect(v9.containsKey('smartMonitor'), isFalse);
  });

  test('v9 Smart Monitor preferences are preserved during migration', () {
    final config = <String, Object?>{
      'rules': [
        {
          'channel': 'tempHigh',
          'enabled': true,
          'minThreshold': null,
          'maxThreshold': 28.5,
          'cooldownMinutes': 20,
        },
      ],
      'quietHoursStartHour': 23,
      'quietHoursEndHour': 6,
      'manualCheckReminderHours': 12,
    };
    final migrated = SaveMigrator.migrate({
      'schemaVersion': 9,
      'smartMonitor': config,
    });

    expect(migrated['schemaVersion'], 10);
    expect(migrated['smartMonitor'], config);
  });

  test('GameState round-trips typed Smart Monitor settings', () {
    final state = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      rng: SeededRng(7),
    );
    final json = state.toJson();
    expect(json['schemaVersion'], 10);
    expect(
      GameState.fromJson(json).toJson(),
      json,
    );
  });

  test('v9 migration rejects a malformed monitor section', () {
    expect(
      () => SaveMigrator.migrate({
        'schemaVersion': 9,
        'smartMonitor': 'invalid',
      }),
      throwsFormatException,
    );
  });
}
