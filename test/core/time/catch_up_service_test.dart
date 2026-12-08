import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/catch_up_service.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  final start = DateTime.utc(2026, 12, 8);

  GameState createState(DateTime lastSeenUtc) {
    final json = GameState.initial(nowUtc: start, rng: SeededRng(7)).toJson()
      ..['lastSeenUtc'] = lastSeenUtc.toIso8601String();
    return GameState.fromJson(json);
  }

  OfflineSegmentResult advanceWithoutChanges(GameState state, Duration _) {
    return OfflineSegmentResult(state: state);
  }

  test(
    'one day offline advances the same simulation time as live ticks',
    () async {
      final state = createState(start);
      final liveClock = SimClock(initialSimTime: start);
      final result = await const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(days: 1)),
        settings: TimeSettings(permanentFactor: SpeedFactor.x1),
        simulateSegment: (segmentState, simElapsed) {
          liveClock.advance(simElapsed, (_) {});
          return OfflineSegmentResult(
            state: segmentState,
            phaseChanges: 1,
            coinsEarned: 5,
            deaths: const [PlantDeathCause.mold],
          );
        },
      );

      expect(liveClock.simNow, start.add(const Duration(days: 1)));
      expect(result.summary.realTime, const Duration(days: 1));
      expect(result.summary.simulatedTime, const Duration(days: 1));
      expect(result.summary.phaseChanges, 4);
      expect(result.summary.coinsEarned, 20);
      expect(result.summary.deaths, [
        PlantDeathCause.mold,
        PlantDeathCause.mold,
        PlantDeathCause.mold,
        PlantDeathCause.mold,
      ]);
      expect(result.state.lastSeenUtc, start.add(const Duration(days: 1)));
    },
  );

  test('caps catch-up at sixty days and emits a cap warning', () async {
    final state = createState(start);
    final events = <GameEvent>[];
    final now = start.add(const Duration(days: 100));

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: now,
      settings: TimeSettings(permanentFactor: SpeedFactor.x1),
      simulateSegment: advanceWithoutChanges,
      onEvent: events.add,
    );

    expect(result.summary.realTime, const Duration(days: 60));
    expect(result.summary.warnings, [CatchUpWarningReason.catchUpCapped]);
    expect(events, contains(isA<CatchUpCapped>()));
    expect(result.state.lastSeenUtc, now);
  });

  test('a backwards clock produces zero delta and a warning event', () async {
    final state = createState(start);
    final events = <GameEvent>[];

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: start.subtract(const Duration(hours: 1)),
      settings: TimeSettings(permanentFactor: SpeedFactor.x1),
      simulateSegment: advanceWithoutChanges,
      onEvent: events.add,
    );

    expect(result.summary.realTime, Duration.zero);
    expect(result.summary.simulatedTime, Duration.zero);
    expect(result.summary.warnings, [CatchUpWarningReason.clockMovedBackwards]);
    expect(events, contains(isA<ClockMovedBackwards>()));
    expect(result.state.lastSeenUtc, start);
  });

  test('applies boost segments during offline catch-up', () async {
    final state = createState(start);
    final boost = BoostState(
      factor: SpeedFactor.x3,
      startsAtUtc: start.add(const Duration(minutes: 30)),
      endsAtUtc: start.add(const Duration(hours: 1)),
    );
    final events = <GameEvent>[];
    var simulated = Duration.zero;

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: start.add(const Duration(hours: 2)),
      settings: TimeSettings(
        permanentFactor: SpeedFactor.x1,
        activeBoost: boost,
      ),
      simulateSegment: (segmentState, simElapsed) {
        simulated += simElapsed;
        return OfflineSegmentResult(state: segmentState);
      },
      onEvent: events.add,
    );

    expect(simulated, const Duration(hours: 3));
    expect(result.summary.simulatedTime, const Duration(hours: 3));
    expect(events, contains(isA<BoostExpired>()));
  });

  test('processes thirty offline days within the performance budget', () async {
    final state = createState(start);
    final stopwatch = Stopwatch()..start();

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: start.add(const Duration(days: 30)),
      settings: TimeSettings(permanentFactor: SpeedFactor.x1),
      simulateSegment: advanceWithoutChanges,
    );

    stopwatch.stop();
    expect(result.summary.realTime, const Duration(days: 30));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
