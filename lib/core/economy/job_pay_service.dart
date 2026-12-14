import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/jobs/job_schedule.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';

/// Result of settling the completed shifts in one persisted time interval.
final class JobPaySettlement {
  /// Creates a shift-pay settlement.
  const JobPaySettlement({
    required this.state,
    required this.completedShifts,
    required this.coinsEarned,
  });

  /// State containing the credited wallet, when payment was due.
  final GameState state;

  /// Number of completed shifts in the interval.
  final int completedShifts;

  /// Total coins credited for those shifts.
  final int coinsEarned;
}

/// Credits completed work shifts through the wallet's append-only ledger.
final class JobPayService {
  /// Creates the stateless settlement service.
  const JobPayService();

  /// Settles shifts since [GameState.lastSeenUtc] through [nowUtc].
  ///
  /// The job must match the player's persisted selection. The interval is
  /// start-exclusive/end-inclusive, so a shift ending at the previous
  /// checkpoint cannot be credited again. Endpoint offsets make local
  /// wall-clock calculations deterministic across DST changes.
  JobPaySettlement settle({
    required GameState state,
    required JobDef currentJob,
    required DateTime nowUtc,
    Duration utcOffsetAtStart = Duration.zero,
    Duration utcOffsetAtEnd = Duration.zero,
  }) {
    final now = nowUtc.toUtc();
    if (state.player.jobId != currentJob.id ||
        !now.isAfter(state.lastSeenUtc)) {
      return JobPaySettlement(
        state: state,
        completedShifts: 0,
        coinsEarned: 0,
      );
    }

    final schedule = JobSchedule(currentJob: currentJob);
    final shifts = schedule.completedShifts(
      LocalTimeView(state.lastSeenUtc, utcOffsetAtStart),
      LocalTimeView(now, utcOffsetAtEnd),
    );
    final amount = shifts * currentJob.payPerShift;
    if (amount == 0) {
      return JobPaySettlement(
        state: state.copyWith(lastSeenUtc: now),
        completedShifts: shifts,
        coinsEarned: 0,
      );
    }

    final transaction = state.wallet.credit(
      amount: amount,
      reason: WalletReason.jobPay,
      atUtc: now,
    );
    if (transaction is! WalletTransactionApplied) {
      throw StateError('A validated job-pay credit was rejected.');
    }
    return JobPaySettlement(
      state: state.copyWith(wallet: transaction.wallet, lastSeenUtc: now),
      completedShifts: shifts,
      coinsEarned: amount,
    );
  }
}
