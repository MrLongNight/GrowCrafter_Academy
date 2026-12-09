import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  final start = DateTime.utc(2026, 12, 8, 10);

  test('splits a period at boost start and expiry', () {
    final boost = BoostState(
      factor: SpeedFactor.x3,
      startsAtUtc: start.add(const Duration(minutes: 30)),
      endsAtUtc: start.add(const Duration(hours: 1)),
    );
    final settings = TimeSettings(
      permanentFactor: SpeedFactor.x2,
      activeBoost: boost,
    );
    final events = <GameEvent>[];

    final segments = TimeController.segments(
      start,
      start.add(const Duration(hours: 2)),
      settings,
      onEvent: events.add,
    );

    expect(segments, hasLength(3));
    expect(segments[0].realDelta, const Duration(minutes: 30));
    expect(segments[0].factor, SpeedFactor.x2);
    expect(segments[1].realDelta, const Duration(minutes: 30));
    expect(segments[1].factor, SpeedFactor.x3);
    expect(segments[2].realDelta, const Duration(hours: 1));
    expect(segments[2].factor, SpeedFactor.x2);
    expect(events, [isA<BoostExpired>()]);
  });

  test('handles a boost spanning midnight and normalizes time zones', () {
    final from = DateTime.parse('2026-12-08T23:00:00-05:00');
    final to = DateTime.parse('2026-12-09T01:00:00-05:00');
    final boost = BoostState(
      factor: SpeedFactor.x6,
      startsAtUtc: DateTime.parse('2026-12-08T23:30:00-05:00'),
      endsAtUtc: DateTime.parse('2026-12-09T00:30:00-05:00'),
    );
    final settings = TimeSettings(
      permanentFactor: SpeedFactor.x1,
      activeBoost: boost,
    );

    final segments = TimeController.segments(from, to, settings);

    expect(segments, hasLength(3));
    expect(segments[0].realDelta, const Duration(minutes: 30));
    expect(segments[0].factor, SpeedFactor.x1);
    expect(segments[1].realDelta, const Duration(hours: 1));
    expect(segments[1].factor, SpeedFactor.x6);
    expect(segments[2].realDelta, const Duration(minutes: 30));
    expect(segments[2].factor, SpeedFactor.x1);
  });

  test('replacement keeps only one boost and factors are not multiplied', () {
    final first = BoostState(
      factor: SpeedFactor.x3,
      startsAtUtc: start,
      endsAtUtc: start.add(const Duration(hours: 1)),
    );
    final second = BoostState(
      factor: SpeedFactor.x6,
      startsAtUtc: start,
      endsAtUtc: start.add(const Duration(hours: 1)),
    );
    final settings = TimeSettings(
      permanentFactor: SpeedFactor.x2,
      activeBoost: first,
    ).withActiveBoost(second);

    final segments = TimeController.segments(
      start,
      start.add(const Duration(minutes: 30)),
      settings,
    );

    expect(settings.activeBoost, same(second));
    expect(segments, hasLength(1));
    expect(segments.single.factor, SpeedFactor.x6);
    expect(segments.single.simDelta, const Duration(hours: 3));
  });

  test('persists permanent factor and active boost as JSON', () {
    final boost = BoostState(
      factor: SpeedFactor.x6,
      startsAtUtc: start.add(const Duration(minutes: 5)),
      endsAtUtc: start.add(const Duration(minutes: 45)),
    );
    final settings = TimeSettings(
      permanentFactor: SpeedFactor.x2,
      activeBoost: boost,
    );

    final json = settings.toJson();
    final restored = TimeSettings.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.activeBoost?.factor, SpeedFactor.x6);
    expect(restored.activeBoost?.startsAtUtc, boost.startsAtUtc);
    expect(restored.activeBoost?.endsAtUtc, boost.endsAtUtc);
  });

  test('rejects invalid persisted time settings', () {
    expect(
      () => TimeSettings.fromJson(<String, Object?>{
        'permanentFactor': 'x3',
        'activeBoost': null,
      }),
      throwsFormatException,
    );
    expect(
      () => TimeSettings.fromJson(<String, Object?>{
        'permanentFactor': 'x1',
        'activeBoost': <String, Object?>{
          'factor': 'x3',
          'startsAtUtc': start.toIso8601String(),
          'endsAtUtc': start.toIso8601String(),
        },
      }),
      throwsFormatException,
    );
  });

  test('permanent factor accepts only x1 or x2', () {
    expect(
      () => TimeSettings(permanentFactor: SpeedFactor.x3),
      throwsArgumentError,
    );
  });

  test('rejects a boost whose end is not after its start', () {
    expect(
      () => BoostState(
        factor: SpeedFactor.x3,
        startsAtUtc: start,
        endsAtUtc: start,
      ),
      throwsArgumentError,
    );
  });

  test('returns no segments for a non-positive interval', () {
    final settings = TimeSettings(permanentFactor: SpeedFactor.x1);

    expect(TimeController.segments(start, start, settings), isEmpty);
    expect(
      TimeController.segments(
        start,
        start.subtract(const Duration(minutes: 1)),
        settings,
      ),
      isEmpty,
    );
  });
}
