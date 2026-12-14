import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/job_pay_service.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';

void main() {
  final start = DateTime.utc(2026, 12, 7, 17);
  final job = JobDef(
    id: 'warehouse',
    shiftStart: const Duration(hours: 9),
    shiftEnd: const Duration(hours: 17),
    payPerShift: 100,
  );

  GameState stateAt(DateTime lastSeen, {String? selectedJob = 'warehouse'}) {
    return GameState.initial(nowUtc: start, rng: SeededRng(7)).copyWith(
      lastSeenUtc: lastSeen,
      player: PlayerState(appearance: const {}, jobId: selectedJob),
    );
  }

  test('credits completed weekday shifts once through the wallet ledger', () {
    final initial = stateAt(start);
    final result = const JobPayService().settle(
      state: initial,
      currentJob: job,
      nowUtc: DateTime.utc(2026, 12, 9, 18),
    );

    expect(result.completedShifts, 2);
    expect(result.coinsEarned, 200);
    expect(result.state.wallet.coins, 700);
    expect(result.state.wallet.ledger, hasLength(1));
    expect(result.state.wallet.ledger.single.reason, WalletReason.jobPay);
    expect(result.state.wallet.ledger.single.amount, 200);
    expect(result.state.wallet.ledger.single.balanceAfter, 700);
  });

  test('does not pay when the job does not match the selected job', () {
    final result = const JobPayService().settle(
      state: stateAt(start, selectedJob: 'retail'),
      currentJob: job,
      nowUtc: DateTime.utc(2026, 12, 9, 18),
    );

    expect(result.completedShifts, 0);
    expect(result.coinsEarned, 0);
    expect(result.state.wallet.coins, 500);
    expect(result.state.wallet.ledger, isEmpty);
  });

  test('does not pay an unfinished shift or weekend day', () {
    final result = const JobPayService().settle(
      state: stateAt(DateTime.utc(2026, 12, 11, 17)),
      currentJob: job,
      nowUtc: DateTime.utc(2026, 12, 14, 16, 59),
    );

    expect(result.completedShifts, 0);
    expect(result.coinsEarned, 0);
    expect(result.state.wallet.coins, 500);
  });

  test('uses local offsets at both ends of a daylight-saving interval', () {
    final initial = stateAt(DateTime.utc(2026, 3, 27, 8));
    final result = const JobPayService().settle(
      state: initial,
      currentJob: job,
      nowUtc: DateTime.utc(2026, 3, 30, 16),
      utcOffsetAtStart: const Duration(hours: 1),
      utcOffsetAtEnd: const Duration(hours: 2),
    );

    expect(result.completedShifts, 2);
    expect(result.coinsEarned, 200);
  });

  test(
    'settling the returned state again cannot pay the same interval twice',
    () {
      final service = const JobPayService();
      final first = service.settle(
        state: stateAt(start),
        currentJob: job,
        nowUtc: DateTime.utc(2026, 12, 8, 18),
      );
      final second = service.settle(
        state: first.state,
        currentJob: job,
        nowUtc: DateTime.utc(2026, 12, 8, 18),
      );

      expect(first.coinsEarned, 100);
      expect(second.coinsEarned, 0);
      expect(second.state.wallet.coins, 600);
      expect(second.state.wallet.ledger, hasLength(1));
    },
  );
}
