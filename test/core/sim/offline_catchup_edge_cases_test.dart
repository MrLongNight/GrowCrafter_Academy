import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/catch_up_service.dart';

OfflineSegmentResult _advanceWithoutChanges(GameState state, Duration _) =>
    OfflineSegmentResult(state: state);

GameState _stateAt(DateTime lastSeenUtc) =>
    GameState.initial(nowUtc: lastSeenUtc, rng: SeededRng(41));

void main() {
  final start = DateTime.utc(2026, 12, 31);

  test(
    'backwards device clock emits a warning without rewinding the save',
    () async {
      final initial = _stateAt(start);
      final events = <GameEvent>[];

      final result = await const CatchUpService().run(
        state: initial,
        nowUtc: start.subtract(const Duration(hours: 4)),
        simulateSegment: _advanceWithoutChanges,
        onEvent: events.add,
      );

      expect(result.summary.realTime, Duration.zero);
      expect(result.summary.simulatedTime, Duration.zero);
      expect(result.summary.warnings, [
        CatchUpWarningReason.clockMovedBackwards,
      ]);
      expect(events.whereType<ClockMovedBackwards>(), hasLength(1));
      expect(result.state.lastSeenUtc, start);
      expect(result.state.sim, initial.sim);
    },
  );

  test(
    'catch-up cap is applied once and records the capped boundary',
    () async {
      final initial = _stateAt(start);
      final now = start.add(const Duration(days: 100));
      final firstEvents = <GameEvent>[];

      final first = await const CatchUpService().run(
        state: initial,
        nowUtc: now,
        simulateSegment: _advanceWithoutChanges,
        onEvent: firstEvents.add,
      );

      expect(first.summary.realTime, CatchUpService.maxCatchUp);
      expect(first.summary.warnings, [CatchUpWarningReason.catchUpCapped]);
      expect(firstEvents.whereType<CatchUpCapped>(), hasLength(1));
      expect(first.state.lastSeenUtc, now);

      final second = await const CatchUpService().run(
        state: first.state,
        nowUtc: now,
        simulateSegment: _advanceWithoutChanges,
      );

      expect(second.summary.realTime, Duration.zero);
      expect(second.summary.simulatedTime, Duration.zero);
      expect(second.summary.warnings, isEmpty);
      expect(second.state.toJson(), first.state.toJson());
    },
  );

  test(
    'repeating the same catch-up instant does not drift game state',
    () async {
      final initial = _stateAt(start);
      final now = start.add(const Duration(minutes: 30));

      final first = await const CatchUpService().run(
        state: initial,
        nowUtc: now,
        simulateSegment: _advanceWithoutChanges,
      );
      final repeated = await const CatchUpService().run(
        state: first.state,
        nowUtc: now,
        simulateSegment: _advanceWithoutChanges,
      );

      expect(first.summary.realTime, const Duration(minutes: 30));
      expect(repeated.summary.realTime, Duration.zero);
      expect(repeated.summary.simulatedTime, Duration.zero);
      expect(repeated.state.toJson(), first.state.toJson());
    },
  );

  test(
    'an interval exactly at the catch-up cap is not reported as capped',
    () async {
      final initial = _stateAt(start);
      final now = start.add(CatchUpService.maxCatchUp);
      final events = <GameEvent>[];

      final result = await const CatchUpService().run(
        state: initial,
        nowUtc: now,
        simulateSegment: _advanceWithoutChanges,
        onEvent: events.add,
      );

      expect(result.summary.realTime, CatchUpService.maxCatchUp);
      expect(result.summary.warnings, isEmpty);
      expect(events.whereType<CatchUpCapped>(), isEmpty);
      expect(result.state.lastSeenUtc, now);
    },
  );
}
