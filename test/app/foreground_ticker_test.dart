// Ticker calls are intentionally separated by deterministic clock advances.
// ignore_for_file: cascade_invocations

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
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

  test('publishes the committed state after each foreground tick', () {
    final clock = FakeClock(start);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final session = container.read(gameSessionProvider.notifier);
    session.currentState = GameState.initial(nowUtc: start, rng: SeededRng(7));
    GameState? observed;
    final ticker = ForegroundTicker(
      session: session,
      clock: clock,
      onStateUpdated: (state) => observed = state,
    );

    ticker.start();
    clock.advance(const Duration(seconds: 1));
    ticker.tick();

    expect(observed, same(session.state));
    ticker.dispose();
  });

  test('credits a shift completed during foreground ticking', () {
    final shiftEnd = DateTime.utc(2026, 12, 9, 17);
    final clock = FakeClock(shiftEnd.subtract(const Duration(seconds: 1)));
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final session = container.read(gameSessionProvider.notifier);
    final initial = GameState.initial(nowUtc: clock.nowUtc(), rng: SeededRng(7))
        .copyWith(
          player: PlayerState(appearance: const {}, jobId: 'warehouse'),
        );
    session.currentState = initial;
    final ticker = ForegroundTicker(
      session: session,
      clock: clock,
      currentJob: JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      ),
    );

    ticker.start();
    clock.advance(const Duration(seconds: 1));
    ticker.tick();

    expect(session.state!.wallet.coins, 600);
    expect(session.state!.wallet.ledger, hasLength(1));
    expect(session.state!.wallet.ledger.single.reason, WalletReason.jobPay);
    ticker.dispose();
  });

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
