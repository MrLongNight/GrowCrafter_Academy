import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_restore_validator.dart';

void main() {
  GameState createState({
    required DateTime createdAtUtc,
    required DateTime lastSeenUtc,
  }) {
    final json = GameState.initial(
      nowUtc: createdAtUtc,
      rng: SeededRng(1),
    ).toJson()..['lastSeenUtc'] = lastSeenUtc.toUtc().toIso8601String();
    return GameState.fromJson(json);
  }

  test('accepts UTC timestamps after a time-zone offset change', () {
    final state = createState(
      createdAtUtc: DateTime.utc(2026, 12, 7, 12),
      lastSeenUtc: DateTime.utc(2026, 12, 7, 12),
    );

    final warnings = SaveRestoreValidator.inspect(
      state: state,
      nowUtc: DateTime.parse('2026-12-07T13:01:00+01:00'),
    );

    expect(warnings, isEmpty);
  });

  test('warns when lastSeenUtc is too far in the future', () {
    final state = createState(
      createdAtUtc: DateTime.utc(2026, 12, 7, 12),
      lastSeenUtc: DateTime.utc(2026, 12, 7, 12, 10),
    );

    final warnings = SaveRestoreValidator.inspect(
      state: state,
      nowUtc: DateTime.utc(2026, 12, 7, 12),
    );

    expect(warnings, [SaveRestoreWarningReason.lastSeenInFuture]);
  });

  test('warns when lastSeenUtc predates save creation', () {
    final state = createState(
      createdAtUtc: DateTime.utc(2026, 12, 7, 12),
      lastSeenUtc: DateTime.utc(2026, 12, 7, 11),
    );

    final warnings = SaveRestoreValidator.inspect(
      state: state,
      nowUtc: DateTime.utc(2026, 12, 7, 12),
    );

    expect(warnings, [SaveRestoreWarningReason.lastSeenBeforeCreation]);
  });
}
