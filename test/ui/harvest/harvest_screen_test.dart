import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/harvest/harvest_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('surplus must be disposed before a harvest can be completed', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    final now = DateTime.utc(2026, 12, 15, 12);
    final state = GameState.initial(nowUtc: now, rng: SeededRng(42));
    const result = HarvestResult(
      wetWeightGrams: 250,
      dryWeightGrams: 55,
      qualityFactor: 0.8,
      lightEnergyFactor: 1,
      careYieldFactor: 1,
      stressFactor: 1,
      potSizeFactor: 1,
      plantDensityFactor: 1,
      ripenessYieldFactor: 1,
    );
    final process =
        HarvestProcess.start(
              id: 'harvest-test',
              plantId: 'plant-test',
              strainId: 'amber_drift',
              harvestedAtUtc: now,
              harvest: result,
            )
            .advanceDrying(
              elapsed: const Duration(days: 10),
              temperatureCelsius: 20,
              relativeHumidityPercent: 60,
            )
            .startCuring()
            .advanceCuring(
              elapsed: const Duration(days: 1),
              roomHumidityPercent: 60,
            )
            .finishCuring();
    final simSeconds =
        SimClock.fromState(state.sim).simNow.millisecondsSinceEpoch ~/ 1000;
    final session = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(session.dispose);
    session.read(gameSessionProvider.notifier).currentState = state.copyWith(
      harvests: [
        {
          ...process.toJson(),
          'storedWeightGrams': 55.0,
          'lastAdvancedSimSeconds': simSeconds,
        },
      ],
    );

    final playedCues = <AudioCue>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: session,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScaffoldMessenger(
            child: Scaffold(
              body: HarvestScreen(
                onBack: () {},
                onPlayAudio: playedCues.add,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Zurück'), findsOneWidget);
    expect(find.byKey(const Key('harvest-dispose-surplus')), findsOneWidget);
    expect(find.byKey(const Key('harvest-complete')), findsNothing);

    await tester.tap(find.byKey(const Key('harvest-dispose-surplus')));
    await tester.pumpAndSettle();
    expect(find.text('Überschussentsorgung'), findsOneWidget);

    await tester.tap(find.text('Auswahl bestätigen'));
    await tester.pumpAndSettle();

    final afterDisposal = session.read(gameSessionProvider)!;
    final stored = afterDisposal.harvests.single! as Map<String, Object?>;
    expect(stored['storedWeightGrams'], closeTo(50, 0.001));
    expect(playedCues, [AudioCue.uiConfirm]);
    expect(find.byKey(const Key('harvest-dispose-surplus')), findsNothing);
    expect(find.byKey(const Key('harvest-complete')), findsOneWidget);

    await tester.tap(find.byKey(const Key('harvest-complete')));
    await tester.pumpAndSettle();

    final completed =
        session.read(gameSessionProvider)!.harvests.single!
            as Map<String, Object?>;
    expect(completed['stage'], HarvestProcessStage.completed.name);
    expect(find.textContaining('Der Grow wurde abgeschlossen'), findsOneWidget);
    expect(playedCues, [AudioCue.uiConfirm, AudioCue.uiConfirm]);
  });
}
