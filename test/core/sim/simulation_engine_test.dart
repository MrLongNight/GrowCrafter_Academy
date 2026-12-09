import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

void main() {
  test('one hour equals sixty one-minute advances across serialization', () {
    final start = DateTime.utc(2026, 12, 9);
    final initial = GameState.initial(nowUtc: start, rng: SeededRng(42));
    const engine = SimulationEngine();

    final oneChunk = engine.advance(
      initial,
      const Duration(hours: 1),
    );
    var minuteChunks = initial;
    for (var index = 0; index < 60; index++) {
      minuteChunks = engine
          .advance(minuteChunks, const Duration(minutes: 1))
          .state;
      minuteChunks = GameState.fromJson(minuteChunks.toJson());
    }

    expect(oneChunk.state.toJson(), minuteChunks.toJson());
    expect(oneChunk.events, isEmpty);
  });

  test('retains a partial fixed step in the persisted accumulator', () {
    final start = DateTime.utc(2026, 12, 9);
    final initial = GameState.initial(nowUtc: start, rng: SeededRng(7));

    final result = const SimulationEngine().advance(
      initial,
      const Duration(seconds: 90),
    );

    expect(result.state.sim['nowUtc'], start.add(const Duration(minutes: 1)).toIso8601String());
    expect(
      result.state.sim['accumulatorMicros'],
      const Duration(seconds: 30).inMicroseconds,
    );
  });

  test('rejects negative elapsed simulation time', () {
    final state = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 9),
      rng: SeededRng(3),
    );

    expect(
      () => const SimulationEngine().advance(
        state,
        const Duration(seconds: -1),
      ),
      throwsArgumentError,
    );
  });
}
