/// Immutable definition of a recurring weekday job.
final class JobDef {
  /// Creates a job with a local wall-clock shift and fixed pay per shift.
  JobDef({
    required this.id,
    required this.shiftStart,
    required this.shiftEnd,
    required this.payPerShift,
  }) {
    const day = Duration(days: 1);
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Must not be empty.');
    }
    if (shiftStart.isNegative || shiftStart >= day) {
      throw ArgumentError.value(
        shiftStart,
        'shiftStart',
        'Must be within a day.',
      );
    }
    if (shiftEnd.isNegative || shiftEnd >= day) {
      throw ArgumentError.value(
        shiftEnd,
        'shiftEnd',
        'Must be within a day.',
      );
    }
    if (shiftStart == shiftEnd) {
      throw ArgumentError('A shift must have a non-zero duration.');
    }
    if (payPerShift < 0) {
      throw ArgumentError.value(
        payPerShift,
        'payPerShift',
        'Must not be negative.',
      );
    }
  }

  /// Stable identifier for this job.
  final String id;

  /// Local wall-clock start time measured from midnight.
  final Duration shiftStart;

  /// Local wall-clock end time measured from midnight.
  final Duration shiftEnd;

  /// Coins paid after one complete shift.
  final int payPerShift;

  /// Whether this shift continues into the following calendar day.
  bool get isOvernight => shiftEnd <= shiftStart;
}
