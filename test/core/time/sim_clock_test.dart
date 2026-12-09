import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/sim_time.dart';

void main() {
  final start = DateTime.utc(2026, 12, 8);

  test('advances full minute steps and retains the remainder', () {
    final clock = SimClock(initialSimTime: start);
    final steps = <Duration>[];

    final count = clock.advance(const Duration(seconds: 125), steps.add);

    expect(count, 2);
    expect(steps, [kSimStep, kSimStep]);
    expect(clock.simNow, start.add(const Duration(minutes: 2)));
    expect(clock.accumulator, const Duration(seconds: 5));
  });

  test('one hour equals sixty one-minute advances', () {
    final single = SimClock(initialSimTime: start);
    final chunked = SimClock(initialSimTime: start);

    final singleSteps = single.advance(const Duration(hours: 1), (_) {});
    var chunkedSteps = 0;
    for (var minute = 0; minute < 60; minute++) {
      chunkedSteps += chunked.advance(const Duration(minutes: 1), (_) {});
    }

    expect(singleSteps, 60);
    expect(chunkedSteps, singleSteps);
    expect(chunked.simNow, single.simNow);
    expect(chunked.accumulator, single.accumulator);
  });

  test('random deterministic chunks produce the same state as one advance', () {
    final rng = SeededRng(42);
    final chunks = List<Duration>.generate(
      200,
      (_) => Duration(seconds: 1 + rng.nextInt(300)),
    );
    final total = chunks.fold<Duration>(
      Duration.zero,
      (sum, chunk) => sum + chunk,
    );
    final reference = SimClock(initialSimTime: start);
    final actual = SimClock(initialSimTime: start);

    final referenceSteps = reference.advance(total, (_) {});
    var actualSteps = 0;
    for (final chunk in chunks) {
      actualSteps += actual.advance(chunk, (_) {});
    }

    expect(actualSteps, referenceSteps);
    expect(actual.simNow, reference.simNow);
    expect(actual.accumulator, reference.accumulator);
  });

  test('serializes and restores the clock remainder before advancing', () {
    final uninterrupted = SimClock(initialSimTime: start);
    final saved = SimClock(initialSimTime: start);

    uninterrupted.advance(const Duration(seconds: 120), (_) {});
    saved.advance(const Duration(seconds: 75), (_) {});
    final restored = SimClock.fromState(saved.toState());
    restored.advance(const Duration(seconds: 45), (_) {});

    expect(restored.simNow, uninterrupted.simNow);
    expect(restored.accumulator, uninterrupted.accumulator);
    expect(restored.toState(), uninterrupted.toState());
  });

  test('rejects invalid serialized clock remainders', () {
    expect(
      () => SimClock.fromState(<String, Object?>{
        'nowUtc': start.toIso8601String(),
        'accumulatorMicros': kSimStep.inMicroseconds,
      }),
      throwsFormatException,
    );
  });

  test('normalizes the initial simulation instant to UTC', () {
    final clock = SimClock(
      initialSimTime: DateTime.parse('2026-12-08T13:00:00+01:00'),
    );

    expect(clock.simNow, DateTime.utc(2026, 12, 8, 12));
  });

  test('rejects negative elapsed time without changing state', () {
    final clock = SimClock(initialSimTime: start);

    expect(
      () => clock.advance(const Duration(seconds: -1), (_) {}),
      throwsArgumentError,
    );
    expect(clock.simNow, start);
    expect(clock.accumulator, Duration.zero);
  });
}
