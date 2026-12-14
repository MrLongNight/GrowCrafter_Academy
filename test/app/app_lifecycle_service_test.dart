// Lifecycle assertions interleave session updates with fake-clock events.
// ignore_for_file: cascade_invocations

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/app_lifecycle_service.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final start = DateTime.utc(2026, 12, 9);

  testWidgets('resumed performs one catch-up and saves once', (tester) async {
    final clock = FakeClock(start);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final session = container.read(gameSessionProvider.notifier);
    session.currentState = GameState.initial(nowUtc: start, rng: SeededRng(7));
    final ticker = ForegroundTicker(session: session, clock: clock);
    var saves = 0;
    final service = AppLifecycleService(
      session: session,
      clock: clock,
      ticker: ticker,
      saveState: (_) async {
        saves++;
      },
    )..attach();
    addTearDown(service.dispose);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    saves = 0;
    clock.advance(const Duration(minutes: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();

    expect(saves, 1);
    expect(session.state!.lastSeenUtc, clock.nowUtc());
    expect(ticker.isRunning, isTrue);
  });

  testWidgets('pause settles a shift that ended since the last ticker tick', (
    tester,
  ) async {
    final shiftEnd = DateTime.utc(2026, 12, 9, 17);
    final clock = FakeClock(shiftEnd.subtract(const Duration(seconds: 1)));
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final session = container.read(gameSessionProvider.notifier);
    session.currentState = GameState.initial(
      nowUtc: clock.nowUtc(),
      rng: SeededRng(7),
    ).copyWith(
      player: PlayerState(appearance: const {}, jobId: 'warehouse'),
    );
    final ticker = ForegroundTicker(session: session, clock: clock)..start();
    final service = AppLifecycleService(
      session: session,
      clock: clock,
      ticker: ticker,
      currentJob: JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      ),
      saveState: (_) async {},
    )..attach();
    addTearDown(service.dispose);

    clock.advance(const Duration(seconds: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump();

    expect(session.state!.wallet.coins, 600);
    expect(session.state!.wallet.ledger, hasLength(1));
    expect(session.state!.wallet.ledger.single.reason, WalletReason.jobPay);
    expect(session.state!.lastSeenUtc, shiftEnd);
  });

  testWidgets('paused stops ticker and persists one current snapshot', (
    tester,
  ) async {
    final clock = FakeClock(start);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);
    final session = container.read(gameSessionProvider.notifier);
    session.currentState = GameState.initial(nowUtc: start, rng: SeededRng(7));
    final ticker = ForegroundTicker(session: session, clock: clock)..start();
    var saves = 0;
    final service = AppLifecycleService(
      session: session,
      clock: clock,
      ticker: ticker,
      saveState: (_) async => saves++,
    )..attach();
    addTearDown(service.dispose);

    clock.advance(const Duration(seconds: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump();

    expect(ticker.isRunning, isFalse);
    expect(saves, 1);
    expect(session.state!.lastSeenUtc, clock.nowUtc());
  });
}
