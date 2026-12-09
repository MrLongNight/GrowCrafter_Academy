import 'dart:async';

import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';

/// Controls when the current game snapshot is persisted.
abstract interface class SaveTrigger {
  /// Schedules a throttled foreground save.
  void schedule(GameState state);

  /// Persists [state] immediately, cancelling any pending foreground save.
  Future<void> saveImmediately(GameState state);

  /// Flushes pending work and releases the trigger.
  Future<void> dispose();
}

/// Throttles foreground saves and serializes writes through one queue.
final class DebouncedSaveTrigger implements SaveTrigger {
  /// Creates a trigger with a 60-second foreground interval by default.
  DebouncedSaveTrigger({
    required this.repository,
    this.debounceDuration = const Duration(seconds: 60),
    this.onEvent,
    this.logger,
  });

  /// Repository receiving snapshots.
  final SaveRepository repository;

  /// Minimum interval between foreground save attempts.
  final Duration debounceDuration;

  /// Receives typed persistence events.
  final void Function(GameEvent event)? onEvent;

  /// Optional diagnostic logger.
  final AppLogger? logger;

  Timer? _timer;
  GameState? _pendingState;
  Future<void> _writeQueue = Future<void>.value();
  bool _disposed = false;

  @override
  void schedule(GameState state) {
    if (_disposed) {
      throw StateError('SaveTrigger has been disposed.');
    }
    _pendingState = state;
    _timer ??= Timer(debounceDuration, () {
      _timer = null;
      unawaited(_flushPending());
    });
  }

  @override
  Future<void> saveImmediately(GameState state) async {
    if (_disposed) {
      throw StateError('SaveTrigger has been disposed.');
    }
    _timer?.cancel();
    _timer = null;
    _pendingState = null;
    await _persist(state);
  }

  /// Persists the most recently scheduled snapshot, if any.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    await _flushPending();
    await _writeQueue;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await flush();
  }

  Future<void> _flushPending() async {
    final state = _pendingState;
    if (state == null) {
      return;
    }
    _pendingState = null;
    try {
      await _persist(state);
    } on Object catch (error, stackTrace) {
      _pendingState ??= state;
      logger?.error(
        'Scheduled save failed; it will be retried.',
        tag: 'SaveTrigger',
        error: error,
        stackTrace: stackTrace,
      );
      onEvent?.call(const SaveFailed());
      if (!_disposed) {
        _timer ??= Timer(debounceDuration, () {
          _timer = null;
          unawaited(_flushPending());
        });
      }
    }
  }

  Future<void> _persist(GameState state) {
    final write = _writeQueue.then((_) => repository.save(state));
    _writeQueue = write.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return write;
  }
}
