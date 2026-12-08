import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';

/// Whether the player is currently at home or working.
enum PlayerAvailability {
  /// The player is not currently scheduled to work.
  atHome,

  /// The player is currently within a scheduled shift.
  atWork,
}

/// Calculates recurring weekday shifts and completed-shift pay.
final class JobSchedule {
  /// Creates a schedule for [currentJob].
  const new({required this.currentJob});

  /// Current job definition.
  final JobDef currentJob;

  /// Returns the player's location for the supplied local wall-clock time.
  PlayerAvailability availability(LocalTimeView localTime) {
    final current = localTime.dateTime;
    final todayIsWorkday = _isWeekday(current.weekday);
    final timeOfDay = _timeOfDay(current);

    if (!currentJob.isOvernight) {
      return todayIsWorkday &&
              timeOfDay >= currentJob.shiftStart &&
              timeOfDay < currentJob.shiftEnd
          ? PlayerAvailability.atWork
          : PlayerAvailability.atHome;
    }

    final startedToday = todayIsWorkday && timeOfDay >= currentJob.shiftStart;
    final yesterday = current.subtract(const Duration(days: 1));
    final continuesFromYesterday =
        _isWeekday(yesterday.weekday) && timeOfDay < currentJob.shiftEnd;

    return startedToday || continuesFromYesterday
        ? PlayerAvailability.atWork
        : PlayerAvailability.atHome;
  }

  /// Counts shifts whose scheduled end falls in the supplied local interval.
  ///
  /// The start date determines whether a shift is scheduled (Monday–Friday).
  /// The interval is start-exclusive and end-inclusive, so a shift ending
  /// exactly at [from] is not paid twice.
  int completedShifts(LocalTimeView from, LocalTimeView to) {
    final start = from.dateTime;
    final end = to.dateTime;
    if (!end.isAfter(start)) return 0;

    var count = 0;
    var shiftDate = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).subtract(const Duration(days: 1));
    final lastDate = DateTime.utc(end.year, end.month, end.day);

    while (!shiftDate.isAfter(lastDate)) {
      if (_isWeekday(shiftDate.weekday)) {
        final shiftEndDate = currentJob.isOvernight
            ? shiftDate.add(const Duration(days: 1))
            : shiftDate;
        final localShiftEnd = DateTime.utc(
          shiftEndDate.year,
          shiftEndDate.month,
          shiftEndDate.day,
        ).add(currentJob.shiftEnd);

        if (localShiftEnd.isAfter(start) && !localShiftEnd.isAfter(end)) {
          count++;
        }
      }
      shiftDate = shiftDate.add(const Duration(days: 1));
    }
    return count;
  }

  /// Calculates coins earned for all fully completed shifts in the interval.
  int earnedPay(LocalTimeView from, LocalTimeView to) =>
      completedShifts(from, to) * currentJob.payPerShift;

  static bool _isWeekday(int weekday) =>
      weekday >= DateTime.monday && weekday <= DateTime.friday;

  static Duration _timeOfDay(DateTime dateTime) => Duration(
    hours: dateTime.hour,
    minutes: dateTime.minute,
    seconds: dateTime.second,
    milliseconds: dateTime.millisecond,
    microseconds: dateTime.microsecond,
  );
}
