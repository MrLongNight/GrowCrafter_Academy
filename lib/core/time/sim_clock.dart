import 'package:growcrafter_academy/core/time/sim_time.dart';

/// Deterministic simulation clock driven only by elapsed simulation time.
final class SimClock {
  /// Creates a simulation clock at [initialSimTime].
  SimClock({required DateTime initialSimTime})
    : _simNow = initialSimTime.toUtc();

  DateTime _simNow;
  Duration _accumulator = Duration.zero;

  /// Current simulation instant, normalized to UTC.
  DateTime get simNow => _simNow;

  /// Unconsumed elapsed simulation time below one full tick.
  Duration get accumulator => _accumulator;

  /// Accumulates [simElapsed] and runs [onStep] once per complete [kSimStep].
  ///
  /// Returns the number of fixed steps executed. Negative elapsed time is
  /// rejected so the simulation timeline can never move backwards.
  int advance(Duration simElapsed, void Function(Duration step) onStep) {
    if (simElapsed.isNegative) {
      throw ArgumentError.value(simElapsed, 'simElapsed');
    }

    _accumulator += simElapsed;
    var steps = 0;
    while (_accumulator >= kSimStep) {
      _accumulator -= kSimStep;
      _simNow = _simNow.add(kSimStep);
      onStep(kSimStep);
      steps++;
    }
    return steps;
  }
}
