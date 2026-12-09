import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/config/economy_config.dart';
import 'package:growcrafter_academy/core/config/job_config.dart';
import 'package:growcrafter_academy/core/config/time_config.dart';

void main() {
  test('MVP economy, job, and catch-up constants stay explicit', () {
    expect(startingCoins, 500);
    expect(kMidShiftJobChangePayoutPercent, 50);
    expect(kJobChangeCooldown, const Duration(hours: 48));
    expect(maxCatchUpDuration, const Duration(days: 60));
    expect(maxCatchUpChunkRealTime, const Duration(hours: 6));
    expect(catchUpIsolateThreshold, const Duration(hours: 1));
    expect(catchUpYieldEverySimulationSteps, 5000);
  });
}
