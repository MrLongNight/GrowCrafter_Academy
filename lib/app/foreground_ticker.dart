import 'dart:async';

import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

/// Advances simulation time once per foreground second.
final class ForegroundTicker {
  /// Creates a ticker with injectable time and event delivery.
  ForegroundTicker({
    required this.session,
    required this.clock,
    this.onEvent,
  });

  /// Session receiving updated snapshots.
  final GameSession session;

  /// Real-time source used for deterministic tests.
  final Clock clock;

  /// Receives boost and simulation events.
  final void Function(GameEvent event)? onEvent;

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
    final current = session.state;
    if (previous == null || current == null || !now.isAfter(previous)) {
      return;
    }

    final simClock = SimClock.fromState(current.sim);
    var timeSettings = current.time;
    final events = <GameEvent>[];
    final segments = TimeController.segments(
      previous,
      now,
      timeSettings,
      onEvent: events.add,
    );
    for (final segment in segments) {
      simClock.advance(segment.simDelta, (_) {});
    }

    final boost = timeSettings.activeBoost;
    if (boost != null && !boost.endsAtUtc.isAfter(now)) {
      timeSettings = timeSettings.withoutActiveBoost();
      if (!events.any((event) => event is BoostExpired)) {
        events.add(const BoostExpired());
      }
    }

    final updated = current.copyWith(
      lastSeenUtc: now,
      sim: simClock.toState(),
      time: timeSettings,
    );
    session.applyState(updated);
    session.handleEvents(events);
    for (final event in events) {
      onEvent?.call(event);
    }
    session.scheduleSave();
  }

  /// Releases the periodic timer.
  void dispose() => stop();
}
