import 'dart:async';

import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/economy/job_pay_service.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void _ignoreEvent(GameEvent event) {}

/// Advances simulation time once per foreground second.
final class ForegroundTicker {
  /// Creates a ticker with injectable time and event callbacks.
  ForegroundTicker({
    required this.session,
    required this.clock,
    this.onEvent,
    this.onStateUpdated,
    this.engine = const SimulationEngine(),
    this.currentJob,
    this.utcOffset = Duration.zero,
    this.utcOffsetFor,
  });

  /// Session receiving updated snapshots.
  final GameSession session;

  /// Real-time source used for deterministic tests.
  final Clock clock;

  /// Receives boost and simulation events.
  final void Function(GameEvent event)? onEvent;

  /// Receives each committed foreground state snapshot after simulation.
  final void Function(GameState state)? onStateUpdated;

  /// Pure simulation engine used for each elapsed time segment.
  final SimulationEngine engine;

  /// Selected job definition used to settle completed shifts.
  final JobDef? currentJob;

  /// Current local UTC offset supplied by the platform time adapter.
  final Duration utcOffset;

  /// Resolves historical local offsets when the platform exposes a time zone.
  final Duration Function(DateTime utcInstant)? utcOffsetFor;

  Timer? _timer;
  DateTime? _lastTickUtc;
  bool _running = false;

  /// Whether the ticker is currently active.
  bool get isRunning => _running;

  /// Starts ticking; repeated calls do not create another timer.
  void start() {
    if (_running) return;
    _running = true;
    _lastTickUtc = clock.nowUtc();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Stops the timer without advancing time.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _running = false;
    _lastTickUtc = null;
  }

  /// Applies elapsed real time since the previous tick.
  void tick() {
    if (!_running) return;
    final now = clock.nowUtc();
    final previous = _lastTickUtc;
    _lastTickUtc = now;
    final current = session.currentState;
    if (previous == null || current == null || !now.isAfter(previous)) {
      return;
    }

    var nextState = current;
    var timeSettings = current.time;
    final events = <GameEvent>[];
    final segments = TimeController.segments(
      previous,
      now,
      timeSettings,
      onEvent: events.add,
    );
    for (final segment in segments) {
      final output = engine.advance(nextState, segment.simDelta);
      nextState = output.state;
      events.addAll(output.events);
    }

    final boost = timeSettings.activeBoost;
    if (boost != null && !boost.endsAtUtc.isAfter(now)) {
      timeSettings = timeSettings.withoutActiveBoost();
      if (!events.any((event) => event is BoostExpired)) {
        events.add(const BoostExpired());
      }
    }

    if (currentJob != null) {
      nextState = const JobPayService()
          .settle(
            state: nextState,
            currentJob: currentJob!,
            nowUtc: now,
            utcOffsetAtStart: utcOffsetFor?.call(previous) ?? utcOffset,
            utcOffsetAtEnd: utcOffsetFor?.call(now) ?? utcOffset,
          )
          .state;
    }
    final updated = nextState.copyWith(lastSeenUtc: now, time: timeSettings);
    session.currentState = updated;
    onStateUpdated?.call(updated);
    session.pendingEvents = events;
    events.forEach(onEvent ?? _ignoreEvent);
    session.scheduleSave();
  }

  /// Releases the periodic timer.
  void dispose() => stop();
}
