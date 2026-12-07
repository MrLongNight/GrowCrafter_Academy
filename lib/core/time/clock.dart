/// Provides the current instant as a UTC timestamp.
abstract interface class Clock {
  /// Returns the current time in UTC.
  DateTime nowUtc();
}

/// Clock backed by the device's system clock.
final class SystemClock implements Clock {
  /// Creates a system clock.
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// Mutable deterministic clock intended for tests and simulations.
final class FakeClock implements Clock {
  /// Creates a fake clock at [initialTime].
  FakeClock(DateTime initialTime) : _nowUtc = initialTime.toUtc();

  DateTime _nowUtc;

  @override
  DateTime nowUtc() => _nowUtc;

  /// Sets the current instant, including allowing backwards time movement.
  void set(DateTime time) {
    _nowUtc = time.toUtc();
  }

  /// Advances the current instant by [duration].
  void advance(Duration duration) {
    _nowUtc = _nowUtc.add(duration);
  }
}
