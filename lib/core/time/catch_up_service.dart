import 'dart:isolate';

import 'package:growcrafter_academy/core/config/time_config.dart';
import 'package:growcrafter_academy/core/economy/job_pay_service.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

/// Result produced by one offline simulation chunk.
final class OfflineSegmentResult {
  /// Creates the outcome for a simulated chunk.
  const new({
    required this.state,
    this.phaseChanges = 0,
    this.coinsEarned = 0,
    this.deaths = const [],
    this.events = const [],
  });

  /// Updated immutable game state.
  final GameState state;

  /// Number of plant phase changes during this chunk.
  final int phaseChanges;

  /// Coins earned during this chunk.
  final int coinsEarned;

  /// Plant death causes encountered during this chunk.
  final List<PlantDeathCause> deaths;

  /// Events emitted by the simulation engine for this chunk.
  final List<GameEvent> events;
}

/// Applies one simulation chunk and returns its updated state and metrics.
///
/// Implementations used by long catch-ups must be top-level functions (not
/// closures capturing UI or service objects) so they can be sent to an isolate.
typedef OfflineSegmentSimulator = OfflineSegmentResult Function(
  GameState state,
  Duration simElapsed,
);

/// Result of applying offline simulation to a saved game.
final class CatchUpResult {
  /// Creates a catch-up result.
  const new({
    required this.state,
    required this.summary,
    required this.events,
    required this.remainingAccumulator,
  });

  /// Updated immutable game state.
  final GameState state;

  /// Aggregate offline summary.
  final OfflineSummary summary;

  /// Events emitted during catch-up, including the summary event.
  final List<GameEvent> events;

  /// Simulated time below one fixed tick that must carry into the next run.
  final Duration remainingAccumulator;
}

/// Applies elapsed offline time in deterministic, bounded chunks.
final class CatchUpService {
  /// Creates the catch-up service.
  const new();

  /// Maximum real time applied during one offline catch-up.
  static const Duration maxCatchUp = maxCatchUpDuration;

  /// Maximum real-time size of a single simulation chunk.
  static const Duration maxChunkRealTime = maxCatchUpChunkRealTime;

  /// Minimum real-time duration moved to a worker isolate.
  static const Duration isolateThreshold = catchUpIsolateThreshold;

  /// Maximum simulated fixed steps between fallback event-loop yields.
  static const int fallbackYieldEverySimulationSteps =
      catchUpYieldEverySimulationSteps;

  /// Applies elapsed time since [GameState.lastSeenUtc].
  ///
  /// Intervals shorter than one hour run synchronously. Longer intervals run
  /// in a worker isolate and exchange only JSON-compatible state/results.
  /// If isolate creation is unavailable, the inline fallback yields after
  /// [fallbackYieldEverySimulationSteps] simulated one-minute steps.
  Future<CatchUpResult> run({
    required GameState state,
    required DateTime nowUtc,
    OfflineSegmentSimulator? simulateSegment,
    SimulationEngine? engine,
    JobDef? currentJob,
    Duration utcOffsetAtStart = Duration.zero,
    Duration utcOffsetAtEnd = Duration.zero,
    void Function(GameEvent event)? onEvent,
  }) async {
    if (simulateSegment == null && engine == null) {
      throw ArgumentError('Provide a simulation engine or segment simulator.');
    }
    final requestedDelta = nowUtc.toUtc().difference(state.lastSeenUtc);
    if (!requestedDelta.isNegative && requestedDelta >= isolateThreshold) {
      try {
        final stateJson = state.toJson();
        final nowUtcIso = nowUtc.toUtc().toIso8601String();
        final payload = await Isolate.run<Map<String, Object?>>(
          () => _runCatchUpIsolate(
            stateJson: stateJson,
            nowUtcIso: nowUtcIso,
            simulateSegment: simulateSegment,
            engineConfigJson: engine?.toJson(),
            jobConfigJson: currentJob?.toJson(),
            utcOffsetAtStartMicros: utcOffsetAtStart.inMicroseconds,
            utcOffsetAtEndMicros: utcOffsetAtEnd.inMicroseconds,
          ),
          debugName: 'growcrafter-catch-up',
        );
        final result = _decodeCatchUpResult(payload);
        if (onEvent != null) {
          result.events.forEach(onEvent);
        }
        return result;
      } on IsolateSpawnException {
        // Continue below using the bounded inline fallback.
        // ignore: avoid_catching_errors
      } on UnsupportedError {
        // Platforms without isolate support use the bounded inline fallback.
      }
    }

    final result = await _runInline(
      state: state,
      nowUtc: nowUtc,
      simulateSegment: simulateSegment,
      engine: engine,
      currentJob: currentJob,
      utcOffsetAtStart: utcOffsetAtStart,
      utcOffsetAtEnd: utcOffsetAtEnd,
      yieldEverySimulationSteps: requestedDelta >= isolateThreshold
          ? fallbackYieldEverySimulationSteps
          : null,
    );
    if (onEvent != null) {
      result.events.forEach(onEvent);
    }
    return result;
  }

  Future<CatchUpResult> _runInline({
    required GameState state,
    required DateTime nowUtc,
    required OfflineSegmentSimulator? simulateSegment,
    required SimulationEngine? engine,
    required JobDef? currentJob,
    required Duration utcOffsetAtStart,
    required Duration utcOffsetAtEnd,
    required int? yieldEverySimulationSteps,
  }) async {
    final now = nowUtc.toUtc();
    final requestedDelta = now.difference(state.lastSeenUtc);
    var realDelta = Duration.zero;
    final warnings = <CatchUpWarningReason>[];

    if (requestedDelta.isNegative) {
      warnings.add(CatchUpWarningReason.clockMovedBackwards);
    } else if (requestedDelta > maxCatchUp) {
      realDelta = maxCatchUp;
      warnings.add(CatchUpWarningReason.catchUpCapped);
    } else {
      realDelta = requestedDelta;
    }

    final end = state.lastSeenUtc.add(realDelta);
    final events = <GameEvent>[];
    final simClock = SimClock.fromState(state.sim);
    var timeSettings = state.time;
    final segments = TimeController.segments(
      state.lastSeenUtc,
      end,
      timeSettings,
      onEvent: events.add,
    );

    var currentState = state;
    var processedRealTime = Duration.zero;
    var simulatedTime = Duration.zero;
    var phaseChanges = 0;
    var coinsEarned = 0;
    var simulatedStepsSinceYield = 0;
    final deaths = <PlantDeathCause>[];

    for (final segment in segments) {
      var remaining = segment.realDelta;
      while (remaining > Duration.zero) {
        var realChunkLimit = maxChunkRealTime;
        if (yieldEverySimulationSteps != null) {
          final stepsRemaining =
              yieldEverySimulationSteps - simulatedStepsSinceYield;
          final simulationMicrosRemaining =
              stepsRemaining * const Duration(minutes: 1).inMicroseconds -
              simClock.accumulator.inMicroseconds;
          var realMicrosUntilYield =
              simulationMicrosRemaining ~/ segment.factor.multiplier;
          if (realMicrosUntilYield < 1) {
            realMicrosUntilYield = 1;
          }
          final yieldChunkLimit = Duration(microseconds: realMicrosUntilYield);
          if (yieldChunkLimit < realChunkLimit) {
            realChunkLimit = yieldChunkLimit;
          }
        }
        final realChunk = remaining > realChunkLimit
            ? realChunkLimit
            : remaining;
        final simChunk = realChunk * segment.factor.multiplier;
        final previousSimNow = simClock.simNow;
        final outcome = engine != null
            ? _simulateWithEngine(engine, currentState, simChunk)
            : simulateSegment!(currentState, simChunk);
        simClock.advance(simChunk, (_) {});

        currentState = outcome.state;
        processedRealTime += realChunk;
        simulatedTime += simChunk;
        phaseChanges += outcome.phaseChanges;
        coinsEarned += outcome.coinsEarned;
        deaths.addAll(outcome.deaths);
        events.addAll(outcome.events);
        for (final cause in outcome.deaths) {
          if (!outcome.events.whereType<PlantDied>().any(
            (event) => event.cause == cause,
          )) {
            events.add(PlantDied(cause: cause));
          }
        }
        remaining -= realChunk;

        if (yieldEverySimulationSteps != null) {
          simulatedStepsSinceYield += simClock.simNow
              .difference(previousSimNow)
              .inMinutes;
          if (simulatedStepsSinceYield >= yieldEverySimulationSteps) {
            await Future<void>.delayed(Duration.zero);
            simulatedStepsSinceYield = 0;
          }
        }
      }
    }

    final activeBoost = timeSettings.activeBoost;
    if (activeBoost != null && !activeBoost.endsAtUtc.isAfter(now)) {
      if (!events.any((event) => event is BoostExpired)) {
        events.add(const BoostExpired());
      }
      timeSettings = timeSettings.withoutActiveBoost();
    }

    for (final warning in warnings) {
      switch (warning) {
        case CatchUpWarningReason.clockMovedBackwards:
          events.add(const ClockMovedBackwards());
        case CatchUpWarningReason.catchUpCapped:
          events.add(const CatchUpCapped());
      }
    }
    final settlementEnd = state.lastSeenUtc.add(realDelta);
    if (currentJob != null && !requestedDelta.isNegative) {
      final settlement = const JobPayService().settle(
        state: currentState,
        currentJob: currentJob,
        nowUtc: settlementEnd,
        utcOffsetAtStart: utcOffsetAtStart,
        utcOffsetAtEnd: utcOffsetAtEnd,
      );
      currentState = settlement.state;
      coinsEarned += settlement.coinsEarned;
    }

    final lastSeen = requestedDelta.isNegative ? state.lastSeenUtc : now;
    final updatedState = currentState.copyWith(
      lastSeenUtc: lastSeen,
      sim: simClock.toState(),
      time: timeSettings,
    );
    final summary = OfflineSummary(
      realTime: processedRealTime,
      simulatedTime: simulatedTime,
      coinsEarned: coinsEarned,
      phaseChanges: phaseChanges,
      warnings: List<CatchUpWarningReason>.unmodifiable(warnings),
      deaths: List<PlantDeathCause>.unmodifiable(deaths),
    );
    events.add(summary);

    return CatchUpResult(
      state: updatedState,
      summary: summary,
      events: List<GameEvent>.unmodifiable(events),
      remainingAccumulator: simClock.accumulator,
    );
  }
}

Future<Map<String, Object?>> _runCatchUpIsolate({
  required Map<String, Object?> stateJson,
  required String nowUtcIso,
  required OfflineSegmentSimulator? simulateSegment,
  required Map<String, Object?>? engineConfigJson,
  required Map<String, Object?>? jobConfigJson,
  required int utcOffsetAtStartMicros,
  required int utcOffsetAtEndMicros,
}) async {
  final state = GameState.fromJson(stateJson);
  final engine = engineConfigJson == null
      ? null
      : SimulationEngine.fromJson(engineConfigJson);
  final result = await const CatchUpService()._runInline(
    state: state,
    nowUtc: DateTime.parse(nowUtcIso),
    simulateSegment: simulateSegment,
    engine: engine,
    currentJob: jobConfigJson == null ? null : JobDef.fromJson(jobConfigJson),
    utcOffsetAtStart: Duration(microseconds: utcOffsetAtStartMicros),
    utcOffsetAtEnd: Duration(microseconds: utcOffsetAtEndMicros),
    yieldEverySimulationSteps: null,
  );
  return _encodeCatchUpResult(result);
}

Map<String, Object?> _encodeCatchUpResult(
  CatchUpResult result,
) => <String, Object?>{
  'state': result.state.toJson(),
  'realTimeMicros': result.summary.realTime.inMicroseconds,
  'simulatedTimeMicros': result.summary.simulatedTime.inMicroseconds,
  'coinsEarned': result.summary.coinsEarned,
  'phaseChanges': result.summary.phaseChanges,
  'warnings': result.summary.warnings.map((warning) => warning.name).toList(),
  'deaths': result.summary.deaths.map((death) => death.name).toList(),
  'deathEvents': result.events
      .whereType<PlantDied>()
      .map(
        (event) => {
          'cause': event.cause.name,
          'contributingFactors': event.contributingFactors,
          'learnLinkId': event.learnLinkId,
          'plantId': event.plantId,
          'timeSeconds': event.timeSeconds,
        },
      )
      .toList(),
  'boostExpired': result.events.any((event) => event is BoostExpired),
  'remainingAccumulatorMicros': result.remainingAccumulator.inMicroseconds,
};

CatchUpResult _decodeCatchUpResult(Map<String, Object?> payload) {
  final stateJson = payload['state']! as Map<String, Object?>;
  final warnings = (payload['warnings']! as List<Object?>)
      .cast<String>()
      .map(CatchUpWarningReason.values.byName)
      .toList(growable: false);
  final deaths = (payload['deaths']! as List<Object?>)
      .cast<String>()
      .map(PlantDeathCause.values.byName)
      .toList(growable: false);
  final summary = OfflineSummary(
    realTime: Duration(microseconds: payload['realTimeMicros']! as int),
    simulatedTime: Duration(
      microseconds: payload['simulatedTimeMicros']! as int,
    ),
    coinsEarned: payload['coinsEarned']! as int,
    phaseChanges: payload['phaseChanges']! as int,
    warnings: List<CatchUpWarningReason>.unmodifiable(warnings),
    deaths: List<PlantDeathCause>.unmodifiable(deaths),
  );
  final events = <GameEvent>[];
  if (payload['boostExpired'] == true) {
    events.add(const BoostExpired());
  }
  for (final warning in warnings) {
    switch (warning) {
      case CatchUpWarningReason.clockMovedBackwards:
        events.add(const ClockMovedBackwards());
      case CatchUpWarningReason.catchUpCapped:
        events.add(const CatchUpCapped());
    }
  }
  final rawDeathEvents = payload['deathEvents'];
  if (rawDeathEvents is List<Object?> && rawDeathEvents.isNotEmpty) {
    for (final rawEvent in rawDeathEvents) {
      if (rawEvent is! Map<String, Object?>) continue;
      events.add(
        PlantDied(
          cause: PlantDeathCause.values.byName(rawEvent['cause']! as String),
          contributingFactors:
              (rawEvent['contributingFactors'] as List<Object?>? ?? const [])
                  .cast<String>(),
          learnLinkId: rawEvent['learnLinkId'] as String?,
          plantId: rawEvent['plantId'] as String?,
          timeSeconds: rawEvent['timeSeconds'] as int?,
        ),
      );
    }
  } else {
    for (final death in deaths) {
      events.add(PlantDied(cause: death));
    }
  }
  events.add(summary);

  return CatchUpResult(
    state: GameState.fromJson(stateJson),
    summary: summary,
    events: List<GameEvent>.unmodifiable(events),
    remainingAccumulator: Duration(
      microseconds: payload['remainingAccumulatorMicros']! as int,
    ),
  );
}

OfflineSegmentResult _simulateWithEngine(
  SimulationEngine engine,
  GameState state,
  Duration elapsed,
) {
  final output = engine.advance(state, elapsed);
  final deaths = output.events
      .whereType<PlantDied>()
      .map((event) => event.cause)
      .toList(growable: false);
  final events = output.events;
  return OfflineSegmentResult(
    state: output.state,
    phaseChanges: output.events.whereType<PlantStageChanged>().length,
    deaths: deaths,
    events: events,
  );
}
