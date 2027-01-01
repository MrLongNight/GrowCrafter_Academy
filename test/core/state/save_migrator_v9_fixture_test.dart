import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';

void main() {
  test('frozen v9 fixture migrates to v10 without losing legacy progress', () {
    final fixture = jsonDecode(
      File('test/fixtures/save/v9.json').readAsStringSync(),
    ) as Map<String, Object?>;

    final migrated = SaveMigrator.migrate(fixture);

    expect(fixture['schemaVersion'], 9);
    expect(migrated['schemaVersion'], 10);
    expect(migrated['smartMonitor'], {
      'rules': <Object?>[],
      'quietHoursStartHour': 22,
      'quietHoursEndHour': 7,
      'manualCheckReminderHours': null,
    });
    expect(migrated['academy'], fixture['academy']);
    expect(migrated['unlocks'], fixture['unlocks']);
    expect(migrated['inventory'], fixture['inventory']);
    expect(migrated['player'], fixture['player']);
    expect(fixture.containsKey('smartMonitor'), isFalse);

    expect(GameState.fromJson(migrated).toJson()['schemaVersion'], 10);
  });
}
