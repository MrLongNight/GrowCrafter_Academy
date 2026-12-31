import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/events/game_event_mapper.dart';

void main() {
  final events = <GameEvent>[
    const PlantStageChanged(fromStageIndex: 1, toStageIndex: 2),
    const PlantDied(cause: PlantDeathCause.mold),
    const HarvestReady(dryWeightGrams: 12.5, qualityScore: 87),
    const SaveRecovered(),
    const BoostExpired(),
    const OfflineSummary(
      realTime: Duration(hours: 8),
      simulatedTime: Duration(days: 1),
      coinsEarned: 30,
      phaseChanges: 2,
    ),
    const SurplusDisposed(disposedGrams: 10, remainingGrams: 50),
    const SaveRestoreWarning(reason: SaveRestoreWarningReason.lastSeenInFuture),
    const GrowTentOpened(),
  ];

  test(
    'exhaustively maps every event to German and English ARB text',
    () async {
      final german = await AppLocalizations.delegate.load(const Locale('de'));
      final english = await AppLocalizations.delegate.load(const Locale('en'));

      for (final event in events) {
        expect(localizeGameEvent(german, event), isNotEmpty);
        expect(localizeGameEvent(english, event), isNotEmpty);
      }
    },
  );

  test('localizes typed death causes instead of exposing enum names', () async {
    final german = await AppLocalizations.delegate.load(const Locale('de'));
    final english = await AppLocalizations.delegate.load(const Locale('en'));

    expect(
      localizeGameEvent(german, const PlantDied(cause: PlantDeathCause.mold)),
      contains('Schimmel'),
    );
    expect(
      localizeGameEvent(english, const PlantDied(cause: PlantDeathCause.mold)),
      contains('Mold'),
    );
  });
}
