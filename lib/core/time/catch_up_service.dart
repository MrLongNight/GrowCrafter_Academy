import 'package:growcrafter_academy/core/config/time_config.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

/// Result produced by one offline simulation chunk.
final class OfflineSegmentResult {
  /// Creates the outcome for a simulated chunk.
  const OfflineSegmentResult({
    required this.state,
    this.phaseChanges = 0,
    this.coinsEarned = 0,
    this.deaths = const [],
  });

  /// Updated immutable game state.
  final GameState state;

  /// Number of plant phase changes during this chunk.
  final int phaseChanges;

  /// Coins earned during this chunk.
  final int coinsEarned;

  /// Plant death causes encountered during this chunk.
  final List<PlantDeathCause> deaths;
}

/// Applies one simulation chunk and returns its updated state and metrics.
typedef OfflineSegmentSimulator = OfflineSegmentResult Function(
  GameState state,
  Duration simElapsed,
);

/// Result of applying offline simulation to a saved game.
final class CatchUpResult {
  /// Creates a catch-up result.
  const CatchUpResult({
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
  const CatchUpService();

  /// Maximum real time applied during one offline catch-up.
  static const maxCatchUp = maxCatchUpDuration;

  /// Maximum real-time size of a single simulation chunk.
  static const maxChunkRealTime = maxCatchUpChunkRealTime;

  /// Long catch-ups yield cooperatively between groups of chunks.
  static const cooperativeYieldThreshold =
      catchUpCooperativeYieldThreshold;

  /// Number of chunks processed between cooperative yields.
  static const yieldEveryChunks = catchUpYieldEveryChunks;

  /// Applies elapsed time since [GameState.lastSeenUtc].
  ///
  /// The interval is clamped to [maxCatchUp], split at persisted boost
  /// boundaries, and passed to [simulateSegment] in bounded real-time chunks.
  /// Long intervals yield to the event loop every [yieldEveryChunks] chunks.
  Future<CatchUpResult> run({
    required GameState state,
    required DateTime nowUtc,
    required OfflineSegmentSimulator simulateSegment,
    void Function(GameEvent event)? onEvent,
  }) async {
    final now = nowUtc.toUtc();
    final requestedDelta = now.difference(
      state.lastSeenUtc,
    );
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
    var chunksProcessed = 0;
    final deaths = <PlantDeathCause>[];

    for (final segment in segments) {
      var remaining = segment.realDelta;
      while (remaining > Duration.zero) {
        final realChunk = remaining > maxChunkRealTime
            ? maxChunkRealTime
            : remaining;
        final simChunk = realChunk * segment.factor.multiplier;
        final outcome = simulateSegment(currentState, simChunk);
        simClock.advance(simChunk, (_) {});

        currentState = outcome.state;
        processedRealTime += realChunk;
        simulatedTime += simChunk;
        phaseChanges += outcome.phaseChanges;
        coinsEarned += outcome.coinsEarned;
        deaths.addAll(outcome.deaths);
        remaining -= realChunk;
        chunksProcessed++;

        if (realDelta > cooperativeYieldThreshold &&
            chunksProcessed % yieldEveryChunks == 0) {
          await Future<void>.delayed(Duration.zero);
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
    for (final death in deaths) {
      events.add(PlantDied(cause: death));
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

    final immutableEvents = List<GameEvent>.unmodifiable(events);
    if (onEvent != null) {
      immutableEvents.forEach(onEvent);
    }

    return CatchUpResult(
      state: updatedState,
      summary: summary,
      events: immutableEvents,
      remainingAccumulator: simClock.accumulator,
    );
  }
}
