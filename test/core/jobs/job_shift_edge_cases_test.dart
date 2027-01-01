import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/jobs/job_change_policy.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/jobs/job_schedule.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';

LocalTimeView local(int year, int month, int day, int hour, [int minute = 0]) =>
    LocalTimeView(DateTime.utc(year, month, day, hour, minute), Duration.zero);

JobDef job({required int start, required int end}) => JobDef(
  id: 'test',
  shiftStart: Duration(hours: start),
  shiftEnd: Duration(hours: end),
  payPerShift: 100,
);

void main() {
  group('JobSchedule shift boundaries', () {
    test('regular shift is start-inclusive and end-exclusive', () {
      final schedule = JobSchedule(currentJob: job(start: 9, end: 17));

      expect(
        schedule.availability(local(2027, 1, 4, 8, 59)),
        PlayerAvailability.atHome,
      );
      expect(
        schedule.availability(local(2027, 1, 4, 9)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 4, 16, 59)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 4, 17)),
        PlayerAvailability.atHome,
      );
    });

    test('regular shifts do not run on weekends', () {
      final schedule = JobSchedule(currentJob: job(start: 9, end: 17));

      expect(
        schedule.availability(local(2027, 1, 2, 10)),
        PlayerAvailability.atHome,
      );
      expect(
        schedule.availability(local(2027, 1, 3, 10)),
        PlayerAvailability.atHome,
      );
    });

    test('overnight shift continues after midnight and ends exclusively', () {
      final schedule = JobSchedule(currentJob: job(start: 22, end: 6));

      expect(
        schedule.availability(local(2027, 1, 4, 23)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 5, 5, 59)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 5, 6)),
        PlayerAvailability.atHome,
      );
    });

    test('Friday overnight shift continues into Saturday but not Sunday', () {
      final schedule = JobSchedule(currentJob: job(start: 22, end: 6));

      expect(
        schedule.availability(local(2027, 1, 8, 23)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 9, 2)),
        PlayerAvailability.atWork,
      );
      expect(
        schedule.availability(local(2027, 1, 10, 2)),
        PlayerAvailability.atHome,
      );
    });

    test('completed overnight shift is paid at its next-day end only once', () {
      final schedule = JobSchedule(currentJob: job(start: 22, end: 6));

      expect(
        schedule.completedShifts(local(2027, 1, 8, 21), local(2027, 1, 9, 6)),
        1,
      );
      expect(
        schedule.completedShifts(local(2027, 1, 9, 6), local(2027, 1, 9, 7)),
        0,
      );
      expect(
        schedule.earnedPay(local(2027, 1, 8, 21), local(2027, 1, 9, 6)),
        100,
      );
    });
  });

  group('JobChangePolicy 48-hour cooldown', () {
    const policy = JobChangePolicy();
    final changedAt = DateTime.utc(2027, 1, 4, 12);

    test('blocks before 48 hours and allows exactly at the boundary', () {
      final blocked = policy.evaluate(
        nowUtc: changedAt.add(const Duration(hours: 47, minutes: 59)),
        lastChangeAtUtc: changedAt,
        isMidShift: false,
        currentShiftPay: 100,
      );
      final allowed = policy.evaluate(
        nowUtc: changedAt.add(const Duration(hours: 48)),
        lastChangeAtUtc: changedAt,
        isMidShift: false,
        currentShiftPay: 100,
      );

      expect(blocked.allowed, isFalse);
      expect(
        blocked.cooldownUntilUtc,
        changedAt.add(const Duration(hours: 48)),
      );
      expect(allowed.allowed, isTrue);
      expect(allowed.blockReason, isNull);
    });
  });
}
