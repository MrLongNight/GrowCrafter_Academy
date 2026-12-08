import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/jobs/job_change_policy.dart';

void main() {
  final policy = const JobChangePolicy();
  final now = DateTime.utc(2026, 12, 8, 12);

  test(
    'mid-shift change pays half and locks the previous job for 48 hours',
    () {
      final decision = policy.evaluate(
        nowUtc: now,
        lastChangeAtUtc: null,
        isMidShift: true,
        currentShiftPay: 101,
      );

      expect(decision.allowed, isTrue);
      expect(decision.payout, 50);
      expect(decision.cooldownUntilUtc, now.add(const Duration(hours: 48)));
      expect(decision.blockReason, isNull);
    },
  );

  test('blocks another change during the previous job cooldown', () {
    final lastChange = now.subtract(const Duration(hours: 24));
    final decision = policy.evaluate(
      nowUtc: now,
      lastChangeAtUtc: lastChange,
      isMidShift: false,
      currentShiftPay: 100,
    );

    expect(decision.allowed, isFalse);
    expect(decision.payout, 0);
    expect(
      decision.cooldownUntilUtc,
      lastChange.add(const Duration(hours: 48)),
    );
    expect(decision.blockReason, JobChangeBlockReason.cooldownActive);
  });

  test('allows a change once the 48-hour cooldown has elapsed', () {
    final lastChange = now.subtract(const Duration(hours: 48));
    final decision = policy.evaluate(
      nowUtc: now,
      lastChangeAtUtc: lastChange,
      isMidShift: false,
      currentShiftPay: 100,
    );

    expect(decision.allowed, isTrue);
    expect(decision.payout, 0);
    expect(decision.cooldownUntilUtc, isNull);
  });

  test('change outside a shift has no payout or cooldown', () {
    final decision = policy.evaluate(
      nowUtc: now,
      lastChangeAtUtc: null,
      isMidShift: false,
      currentShiftPay: 100,
    );

    expect(decision.allowed, isTrue);
    expect(decision.payout, 0);
    expect(decision.cooldownUntilUtc, isNull);
  });

  test('rejects a negative current shift payout', () {
    expect(
      () => policy.evaluate(
        nowUtc: now,
        lastChangeAtUtc: null,
        isMidShift: true,
        currentShiftPay: -1,
      ),
      throwsArgumentError,
    );
  });
}
