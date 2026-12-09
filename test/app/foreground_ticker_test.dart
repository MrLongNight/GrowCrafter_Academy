// Ticker calls are intentionally separated by deterministic clock advances.
// ignore_for_file: cascade_invocations

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  final start = DateTime.utc(2026, 12, 9);

  for (final factor in [SpeedFactor.x1, SpeedFactor.x2]) {
    test('90 foreground seconds advance simulation at ${factor.name}', () {
      final clock = FakeClock(start);
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(clock)],
      );
      addTearDown(container.dispose);
      final session = container.read(gameSessionProvider.notifier);
      final initial = GameState.initial(
        nowUtc: start,
        rng: SeededRng(7),
      ).copyWith(time: TimeSettings(permanentFactor: factor));
      session.currentState = initial;
      final ticker = ForegroundTicker(session: session, clock: clock);

      ticker.start();
      clock.advance(const Duration(seconds: 90));
      ticker.tick();

      final sim = SimClock.fromState(session.state!.sim);
      final elapsed = sim.simNow.difference(start) + sim.accumulator;
      expect(elapsed, const Duration(seconds: 90) * factor.multiplier);
      expect(ticker.isRunning, isTrue);
      ticker.stop();
      expect(ticker.isRunning, isFalse);
    });
  }

  test('repeated start does not create multiple active tickers', () {
    final clock = FakeClock(start);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final ticker = ForegroundTicker(
      session: container.read(gameSessionProvider.notifier),
      clock: clock,
    );

    ticker
      ..start()
      ..start();

    expect(ticker.isRunning, isTrue);
    ticker.dispose();
    expect(ticker.isRunning, isFalse);
  });
}
