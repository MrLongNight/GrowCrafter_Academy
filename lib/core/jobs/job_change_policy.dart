import 'package:growcrafter_academy/core/config/job_config.dart';

/// Reason a requested job change cannot currently be completed.
enum JobChangeBlockReason {
  /// The previous job's post-change cooldown has not elapsed.
  cooldownActive,
}

/// Result of evaluating a job change.
final class JobChangeDecision {
  /// Creates an immutable job-change decision.
  const new({
    required this.allowed,
    required this.payout,
    required this.cooldownUntilUtc,
    required this.blockReason,
  });

  /// Whether the player may change jobs now.
  final bool allowed;

  /// Coins paid for the current shift when changing jobs.
  final int payout;

  /// UTC instant when the cooldown ends, if one is active or created.
  final DateTime? cooldownUntilUtc;

  /// Why the change is blocked, otherwise null.
  final JobChangeBlockReason? blockReason;
}

/// Applies the mid-shift payout and previous-job cooldown rules.
final class JobChangePolicy {
  /// Creates a policy using the configured balancing values.
  const new();

  /// Evaluates a job change at [nowUtc].
  JobChangeDecision evaluate({
    required DateTime nowUtc,
    required DateTime? lastChangeAtUtc,
    required bool isMidShift,
    required int currentShiftPay,
  }) {
    if (currentShiftPay < 0) {
      throw ArgumentError.value(
        currentShiftPay,
        'currentShiftPay',
        'Must not be negative.',
      );
    }

    final now = nowUtc.toUtc();
    if (lastChangeAtUtc != null) {
      final cooldownEnd = lastChangeAtUtc.toUtc().add(kJobChangeCooldown);
      if (now.isBefore(cooldownEnd)) {
        return JobChangeDecision(
          allowed: false,
          payout: 0,
          cooldownUntilUtc: cooldownEnd,
          blockReason: JobChangeBlockReason.cooldownActive,
        );
      }
    }

    return JobChangeDecision(
      allowed: true,
      payout: isMidShift
          ? currentShiftPay * kMidShiftJobChangePayoutPercent ~/ 100
          : 0,
      cooldownUntilUtc: isMidShift ? now.add(kJobChangeCooldown) : null,
      blockReason: null,
    );
  }
}
