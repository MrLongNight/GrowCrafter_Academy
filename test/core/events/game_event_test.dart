import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

void main() {
  test('event variants expose typed keys, severity, and parameters', () {
    final events = <GameEvent>[
      PlantStageChanged(
        fromStageIndex: 1,
        toStageIndex: 2,
        learnLinkId: 'plant-stages',
      ),
      PlantDied(cause: PlantDeathCause.mold),
      HarvestReady(dryWeightGrams: 12.5, qualityScore: 87),
      const SaveRecovered(),
      OfflineSummary(
        realTime: const Duration(hours: 8),
        simulatedTime: const Duration(days: 1),
        coinsEarned: 30,
        phaseChanges: 2,
      ),
      SurplusDisposed(disposedGrams: 10, remainingGrams: 50),
      const SaveRestoreWarning(
        reason: SaveRestoreWarningReason.lastSeenInFuture,
      ),
    ];

    expect(
      events.map((event) => event.messageKey).toSet(),
      GameEventMessageKey.values.toSet(),
    );
    expect(events[0].severity, GameEventSeverity.info);
    expect(events[1].severity, GameEventSeverity.error);
    expect(events[2].severity, GameEventSeverity.success);
    expect(events[3].severity, GameEventSeverity.warning);
    expect(events[0].learnLinkId, 'plant-stages');
    expect(events[1].parameters['cause'], PlantDeathCause.mold);
    expect(events[2].parameters['qualityScore'], 87);
    expect(events[4].parameters['coinsEarned'], 30);
    expect(events[5].parameters['disposedGrams'], 10);
    expect(
      events[6].parameters['reason'],
      SaveRestoreWarningReason.lastSeenInFuture,
    );
  });
}
