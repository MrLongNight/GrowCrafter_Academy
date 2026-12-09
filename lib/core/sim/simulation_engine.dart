import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/sim_time.dart';

/// Immutable result of advancing the simulation.
final class SimulationOutput {
  /// Creates a simulation result.
  SimulationOutput({
    required this.state,
    required List<GameEvent> events,
  }) : events = List<GameEvent>.unmodifiable(events);

  /// Updated game snapshot.
  final GameState state;

  /// Typed events produced by the elapsed simulation interval.
  final List<GameEvent> events;
}

/// Deterministic simulation runner using fixed one-minute steps.
final class SimulationEngine {
  /// Creates a stateless simulation engine.
  const SimulationEngine();

  /// Advances [state] by [simElapsed], retaining any unfinished fixed step.
  SimulationOutput advance(GameState state, Duration simElapsed) {
    final clock = SimClock.fromState(state.sim);
    var nextState = state;
    final events = <GameEvent>[];
    clock.advance(simElapsed, (step) {
      nextState = _step(nextState, step, events);
    });
    nextState = nextState.copyWith(sim: clock.toState());
    return SimulationOutput(state: nextState, events: events);
  }

  GameState _step(
    GameState state,
    Duration step,
    List<GameEvent> events,
  ) {
    // M3.0 establishes fixed-step progression; domain rules are added later.
    if (step != kSimStep) {
      throw ArgumentError.value(step, 'step');
    }
    return state;
  }
}
