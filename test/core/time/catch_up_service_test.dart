import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/catch_up_service.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

OfflineSegmentResult advanceWithoutChanges(GameState state, Duration _) {
  return OfflineSegmentResult(state: state);
}

OfflineSegmentResult advanceWithMetrics(GameState state, Duration _) {
  return OfflineSegmentResult(
    state: state,
    phaseChanges: 1,
    coinsEarned: 5,
    deaths: const [PlantDeathCause.mold],
    events: const [
      PlantDied(
        cause: PlantDeathCause.mold,
        contributingFactors: ['moldPressure', 'highHumidity'],
        plantId: 'plant-1',
        timeSeconds: 123456,
      ),
    ],
  );
}

OfflineSegmentResult captureCurrentIsolate(GameState state, Duration _) {
  return OfflineSegmentResult(
    state: state.copyWith(
      progress: {...state.progress, 'isolateName': Isolate.current.debugName},
    ),
  );
}

void main() {
  final start = DateTime.utc(2026, 12, 8);

  GameState createState(DateTime lastSeenUtc, {TimeSettings? timeSettings}) {
    final effectiveSettings =
        timeSettings ?? TimeSettings(permanentFactor: SpeedFactor.x1);
    final json = GameState.initial(nowUtc: start, rng: SeededRng(7)).toJson();
    json['lastSeenUtc'] = lastSeenUtc.toIso8601String();
    json['time'] = effectiveSettings.toJson();
    return GameState.fromJson(json);
  }

  test(
    'one day offline advances the same simulation time as live ticks',
    () async {
      final state = createState(start);
      final liveClock = SimClock.fromState(state.sim);
      final result = await const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(days: 1)),
        simulateSegment: advanceWithMetrics,
      );

      liveClock.advance(result.summary.simulatedTime, (_) {});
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
      final deathEvents = result.events.whereType<PlantDied>().toList();
      expect(deathEvents, hasLength(4));
      expect(deathEvents.first.plantId, 'plant-1');
      expect(deathEvents.first.timeSeconds, 123456);
      expect(deathEvents.first.contributingFactors, [
        'moldPressure',
        'highHumidity',
      ]);
      expect(result.state.lastSeenUtc, start.add(const Duration(days: 1)));
      expect(result.state.sim, liveClock.toState());
      expect(result.remainingAccumulator, liveClock.accumulator);
    },
  );

  test(
    'offline catch-up credits completed shifts to the wallet ledger',
    () async {
      final job = JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      );
      final from = DateTime.utc(2026, 12, 7, 17);
      final to = DateTime.utc(2026, 12, 9, 18);
      final json = GameState.initial(nowUtc: from, rng: SeededRng(7)).toJson()
        ..['lastSeenUtc'] = from.toIso8601String()
        ..['player'] = <String, Object?>{
          'appearance': <String, Object?>{},
          'jobId': 'warehouse',
        };
      final state = GameState.fromJson(json);

      final result = await const CatchUpService().run(
        state: state,
        nowUtc: to,
        simulateSegment: advanceWithoutChanges,
        currentJob: job,
      );

      expect(result.summary.coinsEarned, 200);
      expect(result.state.wallet.coins, 700);
      expect(result.state.wallet.ledger, hasLength(1));
      expect(result.state.wallet.ledger.single.reason, WalletReason.jobPay);
      expect(result.state.wallet.ledger.single.amount, 200);
      expect(result.state.lastSeenUtc, to);
    },
  );

  test(
    'worker isolate preserves job definition and credits shift pay',
    () async {
      final job = JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      );
      final from = DateTime.utc(2026, 12, 8, 16);
      final to = DateTime.utc(2026, 12, 8, 18);
      final json = GameState.initial(nowUtc: from, rng: SeededRng(7)).toJson()
        ..['lastSeenUtc'] = from.toIso8601String()
        ..['player'] = <String, Object?>{
          'appearance': <String, Object?>{},
          'jobId': 'warehouse',
        };
      final state = GameState.fromJson(json);

      final result = await const CatchUpService().run(
        state: state,
        nowUtc: to,
        simulateSegment: advanceWithoutChanges,
        currentJob: job,
      );

      expect(result.summary.coinsEarned, 100);
      expect(result.state.wallet.coins, 600);
      expect(result.state.wallet.ledger.single.reason, WalletReason.jobPay);
    },
  );

  test(
    '24-hour worker catch-up advances typed plants through SimulationEngine',
    () async {
      final catalog = StrainCatalog.fromJsonString(
        File('game_assets/runtime/data/strains.json').readAsStringSync(),
      );
      final engine = SimulationEngine(
        strains: {
          for (final strain in catalog.availableForMvp) strain.id: strain,
        },
      );
      final state = createState(start).copyWith(
        plants: [
          PlantState(
            id: 'offline-plant',
            strainId: 'amber_drift',
            phenotype: const {},
            stage: PlantStage.vegetative,
            ageSimSeconds: 0,
            size: 0.5,
            moisture: 60,
            nutrients: 60,
            health: 100,
            stress: 0,
            potSizeLiters: 10,
            slotIndex: 0,
            careStats: const {'stageStartedAtSeconds': 0},
          ),
        ],
      );

      final result = await const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(hours: 24)),
        engine: engine,
      );

      expect(result.state.plants.single.ageSimSeconds, 86400);
      expect(result.state.plants.single.moisture, lessThan(60));
      expect(
        result.state.sim['nowUtc'],
        start.add(const Duration(days: 1)).toIso8601String(),
      );
    },
  );

  test('caps catch-up at sixty days and emits a cap warning', () async {
    final state = createState(start);
    final events = <GameEvent>[];
    final now = start.add(const Duration(days: 100));

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: now,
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
      simulateSegment: advanceWithoutChanges,
      onEvent: events.add,
    );

    expect(result.summary.realTime, Duration.zero);
    expect(result.summary.simulatedTime, Duration.zero);
    expect(result.summary.warnings, [CatchUpWarningReason.clockMovedBackwards]);
    expect(events, contains(isA<ClockMovedBackwards>()));
    expect(result.state.lastSeenUtc, start);
  });

  test(
    'persists the unfinished fixed-step remainder during catch-up',
    () async {
      final json = GameState.initial(nowUtc: start, rng: SeededRng(7)).toJson()
        ..['time'] = TimeSettings(permanentFactor: SpeedFactor.x1).toJson()
        ..['sim'] = <String, Object?>{
          'nowUtc': start.toIso8601String(),
          'accumulatorMicros': const Duration(seconds: 45).inMicroseconds,
        };
      final state = GameState.fromJson(json);

      final result = await const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(seconds: 30)),
        simulateSegment: advanceWithoutChanges,
      );

      expect(
        result.state.sim['nowUtc'],
        start.add(const Duration(minutes: 1)).toIso8601String(),
      );
      expect(result.remainingAccumulator, const Duration(seconds: 15));
      expect(
        result.state.sim['accumulatorMicros'],
        const Duration(seconds: 15).inMicroseconds,
      );
    },
  );

  test(
    'applies boost segments and removes the expired boost from the save',
    () async {
      final boost = BoostState(
        factor: SpeedFactor.x3,
        startsAtUtc: start.add(const Duration(minutes: 30)),
        endsAtUtc: start.add(const Duration(hours: 1)),
      );
      final state = createState(
        start,
        timeSettings: TimeSettings(
          permanentFactor: SpeedFactor.x1,
          activeBoost: boost,
        ),
      );
      final events = <GameEvent>[];
      final result = await const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(hours: 2)),
        simulateSegment: advanceWithoutChanges,
        onEvent: events.add,
      );

      expect(result.summary.simulatedTime, const Duration(hours: 3));
      expect(result.state.time.activeBoost, isNull);
      expect(events.whereType<BoostExpired>(), hasLength(1));
    },
  );

  test('processes thirty offline days within the performance budget', () async {
    final state = createState(start);
    final stopwatch = Stopwatch()..start();

    final result = await const CatchUpService().run(
      state: state,
      nowUtc: start.add(const Duration(days: 30)),
      simulateSegment: advanceWithoutChanges,
    );

    stopwatch.stop();
    expect(result.summary.realTime, const Duration(days: 30));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });

  test(
    'long catch-up runs off the main isolate without blocking its timer',
    () async {
      final state = createState(start);
      final timerFired = Completer<void>();
      final stopwatch = Stopwatch()..start();
      Timer.run(() {
        stopwatch.stop();
        timerFired.complete();
      });

      final resultFuture = const CatchUpService().run(
        state: state,
        nowUtc: start.add(const Duration(hours: 1)),
        simulateSegment: captureCurrentIsolate,
      );
      await timerFired.future.timeout(const Duration(milliseconds: 16));
      final result = await resultFuture;

      expect(result.state.progress['isolateName'], 'growcrafter-catch-up');
      expect(stopwatch.elapsed, lessThan(const Duration(milliseconds: 16)));
    },
  );

  test('uses the x1 permanent factor for a new game', () {
    final state = createState(start);

    expect(state.time.permanentFactor, SpeedFactor.x1);
  });

  test(
    'runs a sixty-day ten-times boost catch-up in the worker isolate',
    () async {
      final end = start.add(const Duration(days: 60));
      final state = createState(
        start,
        timeSettings: TimeSettings(
          permanentFactor: SpeedFactor.x1,
          activeBoost: BoostState(
            factor: SpeedFactor.x10,
            startsAtUtc: start,
            endsAtUtc: end,
          ),
        ),
      );
      final stopwatch = Stopwatch()..start();

      final result = await const CatchUpService().run(
        state: state,
        nowUtc: end,
        simulateSegment: advanceWithoutChanges,
      );

      stopwatch.stop();
      expect(result.summary.realTime, const Duration(days: 60));
      expect(result.summary.simulatedTime, const Duration(days: 600));
      expect(result.state.time.activeBoost, isNull);
      expect(result.events.whereType<BoostExpired>(), hasLength(1));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 3)));
      // The test log records the actual GitHub Actions runner measurement.
      // ignore: avoid_print
      print('K7 60-day 10x catch-up: ${stopwatch.elapsedMilliseconds} ms');
    },
  );
}
