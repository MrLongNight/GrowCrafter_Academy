import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

void main() {
  test('event variants expose typed keys, severity, and parameters', () {
    final events = <GameEvent>[
      const PlantStageChanged(
        fromStageIndex: 1,
        toStageIndex: 2,
        learnLinkId: 'plant-stages',
      ),
      const PlantDied(cause: PlantDeathCause.mold),
      const HarvestReady(dryWeightGrams: 12.5, qualityScore: 87),
      const SaveRecovered(),
      const SaveFailed(),
      const BoostExpired(),
      const OfflineSummary(
        realTime: Duration(hours: 8),
        simulatedTime: Duration(days: 1),
        coinsEarned: 30,
        phaseChanges: 2,
      ),
      const SurplusDisposed(disposedGrams: 10, remainingGrams: 50),
      const SaveRestoreWarning(
        reason: SaveRestoreWarningReason.lastSeenInFuture,
      ),
      const ClockMovedBackwards(),
      const CatchUpCapped(),
    ];

    expect(
      events.map((event) => event.messageKey).toSet(),
      GameEventMessageKey.values.toSet(),
    );
    expect(events[0].severity, GameEventSeverity.info);
    expect(events[1].severity, GameEventSeverity.error);
    expect(events[2].severity, GameEventSeverity.success);
    expect(events[3].severity, GameEventSeverity.warning);
    expect(events[4].severity, GameEventSeverity.error);
    expect(events[5].severity, GameEventSeverity.info);
    expect(events[9].severity, GameEventSeverity.warning);
    expect(events[10].severity, GameEventSeverity.warning);
    expect(events[0].learnLinkId, 'plant-stages');
    expect(events[1].parameters['cause'], PlantDeathCause.mold);
    expect(events[2].parameters['qualityScore'], 87);
    expect(events[6].parameters['coinsEarned'], 30);
    expect(events[7].parameters['disposedGrams'], 10);
    expect(
      events[8].parameters['reason'],
      SaveRestoreWarningReason.lastSeenInFuture,
    );
  });
}
