import 'dart:async';

import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';

/// Controls when the current game snapshot is persisted.
abstract interface class SaveTrigger {
  /// Schedules a foreground save after the debounce interval.
  void schedule(GameState state);

  /// Persists [state] immediately, cancelling any pending foreground save.
  Future<void> saveImmediately(GameState state);

  /// Flushes pending work and releases the trigger.
  Future<void> dispose();
}

/// Debounces foreground saves and serializes all writes through one queue.
final class DebouncedSaveTrigger implements SaveTrigger {
  /// Creates a trigger with a 60-second foreground debounce by default.
  new({
    required this.repository,
    this.debounceDuration = const Duration(seconds: 60),
  });

  /// Repository receiving snapshots.
  final SaveRepository repository;

  /// Delay after the latest foreground update before saving.
  final Duration debounceDuration;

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
    _timer?.cancel();
    _timer = Timer(debounceDuration, () {
      unawaited(_flushPending());
    });
  }

  @override
  Future<void> saveImmediately(GameState state) async {
    if (_disposed) {
      throw StateError('SaveTrigger has been disposed.');
    }
    _timer?.cancel();
    _pendingState = null;
    await _persist(state);
  }

  /// Persists the most recently scheduled snapshot, if any.
  Future<void> flush() async {
    _timer?.cancel();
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
    _pendingState = null;
    if (state != null) {
      await _persist(state);
    }
  }

  Future<void> _persist(GameState state) {
    final write = _writeQueue.then((_) => repository.save(state));
    _writeQueue = write.catchError((Object _, StackTrace _) {});
    return write;
  }
}
