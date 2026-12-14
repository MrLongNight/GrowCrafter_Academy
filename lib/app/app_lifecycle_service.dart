import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/economy/job_pay_service.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/catch_up_service.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

void _ignoreEvent(GameEvent event) {}

/// Coordinates save and simulation work across application lifecycle changes.
final class AppLifecycleService with WidgetsBindingObserver {
  /// Creates the lifecycle coordinator.
  AppLifecycleService({
    required this.session,
    required this.clock,
    required this.ticker,
    this.catchUpService = const CatchUpService(),
    this.engine = const SimulationEngine(),
    this.onEvent,
    this.saveState,
    this.currentJob,
    this.utcOffset = Duration.zero,
    this.utcOffsetFor,
  });

  /// Current game session.
  final GameSession session;

  /// Real-time source.
  final Clock clock;

  /// Foreground simulation ticker.
  final ForegroundTicker ticker;

  /// Offline catch-up implementation.
  final CatchUpService catchUpService;

  /// Configured pure simulation engine shared with foreground and offline work.
  final SimulationEngine engine;

  /// Receives lifecycle and catch-up events.
  final void Function(GameEvent event)? onEvent;

  /// Optional persistence seam for deterministic lifecycle tests.
  final Future<void> Function(GameState state)? saveState;

  /// Selected job definition used for offline shift settlement.
  final JobDef? currentJob;

  /// Local UTC offset at resume, supplied by the platform time adapter.
  final Duration utcOffset;

  /// Resolves local offsets for both ends of an offline interval.
  final Duration Function(DateTime utcInstant)? utcOffsetFor;

  bool _attached = false;
  bool _catchUpRunning = false;
  bool _pauseRunning = false;
  bool _isForeground = false;

  /// Registers this observer once.
  void attach() {
    if (_attached) return;
    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(resume());
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        unawaited(pause());
    }
  }

  /// Runs one guarded offline catch-up and starts the foreground ticker.
  Future<void> resume() async {
    _isForeground = true;
    if (_catchUpRunning) return;
    _catchUpRunning = true;
    ticker.stop();
    try {
      if (session.currentState == null) await session.load();
      final current = session.currentState;
      if (current != null) {
        final resumeAtUtc = clock.nowUtc();
        final result = await catchUpService.run(
          state: current,
          nowUtc: resumeAtUtc,
          engine: engine,
          currentJob: currentJob,
          utcOffsetAtStart:
              utcOffsetFor?.call(current.lastSeenUtc) ?? utcOffset,
          utcOffsetAtEnd: utcOffsetFor?.call(resumeAtUtc) ?? utcOffset,
        );
        session.currentState = result.state;
        session.pendingEvents = result.events;
        result.events.forEach(onEvent ?? _ignoreEvent);
        await _save(result.state);
      }
    } finally {
      _catchUpRunning = false;
      if (_isForeground) ticker.start();
    }
  }

  /// Stops foreground work and persists the latest UTC lifecycle timestamp.
  Future<void> pause() async {
    _isForeground = false;
    if (_pauseRunning) return;
    _pauseRunning = true;
    ticker.stop();
    try {
      while (_catchUpRunning) {
        await Future<void>.delayed(Duration.zero);
      }
      final current = session.currentState;
      if (current == null) return;
      final pauseAtUtc = clock.nowUtc();
      final settlement = currentJob == null
          ? null
          : const JobPayService().settle(
              state: current,
              currentJob: currentJob!,
              nowUtc: pauseAtUtc,
              utcOffsetAtStart:
                  utcOffsetFor?.call(current.lastSeenUtc) ?? utcOffset,
              utcOffsetAtEnd: utcOffsetFor?.call(pauseAtUtc) ?? utcOffset,
            );
      final updated = (settlement?.state ?? current).copyWith(
        lastSeenUtc: pauseAtUtc,
      );
      session.currentState = updated;
      await _save(updated);
    } finally {
      _pauseRunning = false;
    }
  }

  Future<void> _save(GameState state) async {
    final persist = saveState;
    if (persist == null) {
      await session.saveImmediately(state);
    } else {
      await persist(state);
    }
  }

  /// Removes the observer and releases the ticker.
  void dispose() {
    ticker.dispose();
    if (_attached) {
      WidgetsBinding.instance.removeObserver(this);
      _attached = false;
    }
  }
}
