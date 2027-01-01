import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/events/game_event_mapper.dart';

void main() {
  const events = <GameEvent>[
    PlantStageChanged(fromStageIndex: 1, toStageIndex: 2),
    PlantDied(cause: PlantDeathCause.mold),
    HarvestReady(dryWeightGrams: 12.5, qualityScore: 87),
    SaveRecovered(),
    SaveFailed(),
    OfflineSummary(
      realTime: Duration(hours: 8),
      simulatedTime: Duration(days: 1),
      coinsEarned: 30,
      phaseChanges: 2,
      warnings: [CatchUpWarningReason.catchUpCapped],
      deaths: [PlantDeathCause.heat],
    ),
    SurplusDisposed(disposedGrams: 10, remainingGrams: 50),
    SaveRestoreWarning(reason: SaveRestoreWarningReason.lastSeenInFuture),
    BoostExpired(),
    ClockMovedBackwards(),
    CatchUpCapped(),
    GrowModeUnlocked(),
    GrowTentOpened(),
    CourseCompleted(),
    EquipmentPurchased(),
    SeedPlanted(),
    PlantCarePerformed(),
  ];

  test('every event subtype has non-empty German and English text', () async {
    final german = await AppLocalizations.delegate.load(const Locale('de'));
    final english = await AppLocalizations.delegate.load(const Locale('en'));

    for (final event in events) {
      expect(
        localizeGameEvent(german, event),
        isNotEmpty,
        reason: 'German localization missing for ${event.runtimeType}',
      );
      expect(
        localizeGameEvent(english, event),
        isNotEmpty,
        reason: 'English localization missing for ${event.runtimeType}',
      );
    }
  });
}
