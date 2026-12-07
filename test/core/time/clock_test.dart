import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';
import 'package:growcrafter_academy/core/time/sim_time.dart';

void main() {
  group('SystemClock', () {
    test('returns a UTC timestamp', () {
      expect(SystemClock().nowUtc().isUtc, isTrue);
    });
  });

  group('FakeClock', () {
    test('normalizes the initial timestamp to UTC', () {
      final clock = FakeClock(DateTime.parse('2026-12-07T12:00:00+02:00'));

      expect(clock.nowUtc(), DateTime.utc(2026, 12, 7, 10));
      expect(clock.nowUtc().isUtc, isTrue);
    });

    test('can be advanced deterministically', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 7));

      clock.advance(const Duration(hours: 3));

      expect(clock.nowUtc(), DateTime.utc(2026, 12, 7, 3));
    });

    test('can represent the system clock moving backwards', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 7, 12));

      clock.set(DateTime.utc(2026, 12, 7, 10));

      expect(clock.nowUtc(), DateTime.utc(2026, 12, 7, 10));
    });
  });

  group('LocalTimeView', () {
    test('applies the injected offset without consulting device timezone', () {
      final view = LocalTimeView(
        DateTime.utc(2026, 12, 7, 12),
        const Duration(hours: 1),
      );

      expect(view.dateTime, DateTime.utc(2026, 12, 7, 13));
      expect(view.utcOffset, const Duration(hours: 1));
    });

    test('handles a daylight-saving offset change explicitly', () {
      final beforeTransition = LocalTimeView(
        DateTime.utc(2026, 3, 29, 0, 30),
        const Duration(hours: 1),
      );
      final afterTransition = LocalTimeView(
        DateTime.utc(2026, 3, 29, 1, 30),
        const Duration(hours: 2),
      );

      expect(beforeTransition.dateTime, DateTime.utc(2026, 3, 29, 1, 30));
      expect(afterTransition.dateTime, DateTime.utc(2026, 3, 29, 3, 30));
    });

    test('preserves the date boundary when applying an offset', () {
      final view = LocalTimeView(
        DateTime.utc(2026, 12, 7, 23, 30),
        const Duration(hours: 1),
      );

      expect(view.dateTime, DateTime.utc(2026, 12, 8, 0, 30));
    });
  });

  test('simulation step is exactly one minute', () {
    expect(kSimStep, const Duration(minutes: 1));
  });
}
