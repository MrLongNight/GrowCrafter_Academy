import 'package:growcrafter_academy/core/time/sim_time.dart';

/// Deterministic simulation clock driven only by elapsed simulation time.
final class SimClock {
  /// Creates a simulation clock at [initialSimTime].
  SimClock({
    required DateTime initialSimTime,
    Duration initialAccumulator = Duration.zero,
  }) : _simNow = initialSimTime.toUtc(),
       _accumulator = initialAccumulator {
    if (initialAccumulator.isNegative || initialAccumulator >= kSimStep) {
      throw ArgumentError.value(initialAccumulator, 'initialAccumulator');
    }
  }

  /// Restores a simulation clock from its persistent JSON state.
  factory SimClock.fromState(Map<String, Object?> state) {
    final rawNow = state['nowUtc'];
    if (rawNow is! String) {
      throw const FormatException('Missing or invalid sim.nowUtc timestamp.');
    }
    final rawAccumulator = state['accumulatorMicros'];
    if (rawAccumulator is! int ||
        rawAccumulator < 0 ||
        rawAccumulator >= kSimStep.inMicroseconds) {
      throw const FormatException('Invalid sim.accumulatorMicros value.');
    }

    late final DateTime initialSimTime;
    try {
      initialSimTime = DateTime.parse(rawNow).toUtc();
    } on FormatException {
      throw const FormatException('Missing or invalid sim.nowUtc timestamp.');
    }

    return SimClock(
      initialSimTime: initialSimTime,
      initialAccumulator: Duration(microseconds: rawAccumulator),
    );
  }

  DateTime _simNow;
  Duration _accumulator;

  /// Current simulation instant, normalized to UTC.
  DateTime get simNow => _simNow;

  /// Unconsumed elapsed simulation time below one full tick.
  Duration get accumulator => _accumulator;

  /// Serializes the simulation instant and remainder for save persistence.
  Map<String, Object?> toState() => <String, Object?>{
    'nowUtc': _simNow.toIso8601String(),
    'accumulatorMicros': _accumulator.inMicroseconds,
  };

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
