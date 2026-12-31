import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/core/events/first_grow_checklist_reducer.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';
import 'package:growcrafter_academy/data/save/save_trigger.dart';

/// Provides the current game session to the application layer.
final gameSessionProvider = NotifierProvider<GameSession, GameState?>(
  GameSession.new,
);

/// Owns the loaded immutable game snapshot and its persistence lifecycle.
final class GameSession extends Notifier<GameState?> {
  SaveRepository? _repository;
  DebouncedSaveTrigger? _saveTrigger;
  final List<GameEvent> _pendingEvents = [];

  @override
  GameState? build() {
    ref.onDispose(() {
      final trigger = _saveTrigger;
      if (trigger != null) unawaited(trigger.dispose());
    });
    return null;
  }

  /// Loads the persisted state or creates a deterministic new game.
  Future<void> load() async {
    final clock = ref.read(clockProvider);
    final repository = _repository ??=
        await SaveRepository.inApplicationSupport(
          onEvent: (event) => pendingEvents = [event],
        );
    _saveTrigger ??= DebouncedSaveTrigger(repository: repository);
    final restored = await repository.loadAndValidate(nowUtc: clock.nowUtc());
    state =
        restored ??
        GameState.initial(nowUtc: clock.nowUtc(), rng: SeededRng(0));
  }

  /// Current immutable game snapshot for lifecycle and ticker services.
  GameState? get currentState => state;

  /// Replaces the active immutable game snapshot.
  set currentState(GameState nextState) => state = nextState;

  /// Events queued for the UI to consume.
  List<GameEvent> get pendingEvents =>
      List<GameEvent>.unmodifiable(_pendingEvents);

  /// Queues events and persists any matching guided-first-grow progress.
  set pendingEvents(List<GameEvent> events) {
    _pendingEvents.addAll(events);
    _applyFirstGrowEvents(events);
  }

  void _applyFirstGrowEvents(List<GameEvent> events) {
    final current = state;
    if (current == null) return;

    final checklistEvents = events
        .where(isFirstGrowChecklistEvent)
        .toList(growable: false);
    if (checklistEvents.isEmpty) return;

    final rawChecklist = current.progress['firstGrowChecklist'];
    final checklist = rawChecklist is Map
        ? Map<String, Object?>.from(rawChecklist)
        : <String, Object?>{};
    final rawCompleted = checklist['completed'];
    final completed = rawCompleted is List
        ? rawCompleted
            .map((value) => value == true)
            .toList(growable: false)
        : const <bool>[];

    var next = completed;
    for (final event in checklistEvents) {
      next = applyFirstGrowEvent(next, event);
    }
    if (_sameChecklistFlags(completed, next)) return;

    checklist['completed'] = next;
    final progress = Map<String, Object?>.of(current.progress)
      ..['firstGrowChecklist'] = checklist;
    state = current.copyWith(progress: progress);
    scheduleSave();
  }

  /// Returns and clears events accumulated since the previous read.
  List<GameEvent> takeEvents() {
    final events = List<GameEvent>.unmodifiable(_pendingEvents);
    _pendingEvents.clear();
    return events;
  }

  /// Schedules a throttled save of the current snapshot.
  void scheduleSave() {
    final current = state;
    if (current != null) _saveTrigger?.schedule(current);
  }

  /// Removes the saved game and clears the active session.
  Future<void> deleteSave() async {
    final repository = _repository ??=
        await SaveRepository.inApplicationSupport();
    final trigger = _saveTrigger;
    if (trigger != null) await trigger.dispose();
    await repository.deleteSave();
    _saveTrigger = DebouncedSaveTrigger(repository: repository);
    _pendingEvents.clear();
    state = null;
  }

  /// Persists [snapshot] immediately, or the current snapshot when omitted.
  Future<void> saveImmediately([GameState? snapshot]) async {
    final current = snapshot ?? state;
    if (current == null) return;
    if (_saveTrigger == null) {
      final repository = _repository ??=
          await SaveRepository.inApplicationSupport();
      _saveTrigger = DebouncedSaveTrigger(repository: repository);
    }
    await _saveTrigger!.saveImmediately(current);
  }
}

bool _sameChecklistFlags(List<bool> left, List<bool> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}

/// Injectable clock shared by lifecycle and foreground services.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
