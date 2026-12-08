import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/jobs/job_schedule.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';

void main() {
  final job = JobDef(
    id: 'grower',
    shiftStart: const Duration(hours: 9),
    shiftEnd: const Duration(hours: 17),
    payPerShift: 100,
  );
  final schedule = JobSchedule(currentJob: job);

  LocalTimeView localTime(int year, int month, int day, int hour) {
    return LocalTimeView(DateTime.utc(year, month, day, hour), Duration.zero);
  }

  test('weekday shift reports at work only during configured hours', () {
    expect(
      schedule.availability(localTime(2026, 12, 7, 10)),
      PlayerAvailability.atWork,
    );
    expect(
      schedule.availability(localTime(2026, 12, 7, 8)),
      PlayerAvailability.atHome,
    );
    expect(
      schedule.availability(localTime(2026, 12, 7, 17)),
      PlayerAvailability.atHome,
    );
  });

  test('weekends remain at home', () {
    expect(
      schedule.availability(localTime(2026, 12, 12, 10)),
      PlayerAvailability.atHome,
    );
    expect(
      schedule.availability(localTime(2026, 12, 13, 10)),
      PlayerAvailability.atHome,
    );
  });

  test('overnight shift remains active after midnight and ends on time', () {
    final nightSchedule = JobSchedule(
      currentJob: JobDef(
        id: 'night',
        shiftStart: const Duration(hours: 22),
        shiftEnd: const Duration(hours: 6),
        payPerShift: 150,
      ),
    );

    expect(
      nightSchedule.availability(localTime(2026, 12, 11, 23)),
      PlayerAvailability.atWork,
    );
    expect(
      nightSchedule.availability(localTime(2026, 12, 12, 2)),
      PlayerAvailability.atWork,
    );
    expect(
      nightSchedule.availability(localTime(2026, 12, 12, 6)),
      PlayerAvailability.atHome,
    );
  });

  test('offline interval pays only fully completed weekday shifts', () {
    final from = localTime(2026, 12, 7, 0);
    final to = localTime(2026, 12, 9, 18);

    expect(schedule.completedShifts(from, to), 3);
    expect(schedule.earnedPay(from, to), 300);
  });

  test(
    'night shift is paid when its end falls inside the offline interval',
    () {
      final nightSchedule = JobSchedule(
        currentJob: JobDef(
          id: 'night',
          shiftStart: const Duration(hours: 22),
          shiftEnd: const Duration(hours: 6),
          payPerShift: 150,
        ),
      );

      final from = localTime(2026, 12, 11, 21);
      final to = localTime(2026, 12, 12, 7);

      expect(nightSchedule.completedShifts(from, to), 1);
      expect(nightSchedule.earnedPay(from, to), 150);
    },
  );

  test('DST Sunday does not count as a completed work shift', () {
    final beforeShiftEnd = LocalTimeView(
      DateTime.utc(2026, 3, 29, 5),
      const Duration(hours: 1),
    );
    final afterShiftEnd = LocalTimeView(
      DateTime.utc(2026, 3, 29, 15),
      const Duration(hours: 2),
    );

    expect(beforeShiftEnd.dateTime, DateTime.utc(2026, 3, 29, 6));
    expect(afterShiftEnd.dateTime, DateTime.utc(2026, 3, 29, 17));
    expect(schedule.completedShifts(beforeShiftEnd, afterShiftEnd), 0);
    expect(schedule.earnedPay(beforeShiftEnd, afterShiftEnd), 0);
  });

  test('counts Friday and Monday shifts across the DST offset change', () {
    final from = LocalTimeView(
      DateTime.utc(2026, 3, 26, 23),
      const Duration(hours: 1),
    );
    final to = LocalTimeView(
      DateTime.utc(2026, 3, 30, 16),
      const Duration(hours: 2),
    );

    expect(from.dateTime, DateTime.utc(2026, 3, 27, 0));
    expect(to.dateTime, DateTime.utc(2026, 3, 30, 18));
    expect(schedule.completedShifts(from, to), 2);
    expect(schedule.earnedPay(from, to), 200);
  });

  test('rejects invalid shift definitions', () {
    expect(
      () => JobDef(
        id: 'invalid',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 9),
        payPerShift: 100,
      ),
      throwsArgumentError,
    );
    expect(
      () => JobDef(
        id: 'invalid',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: -1,
      ),
      throwsArgumentError,
    );
  });
}
