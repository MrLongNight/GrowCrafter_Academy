import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/disposal_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'S10 fallback disposes surplus and persists the retained weight',
    (tester) async {
      final now = DateTime.utc(2026, 12, 31);
      final state = GameState.initial(nowUtc: now, rng: SeededRng(7));
      final session = ProviderContainer(
        overrides: [gameSessionProvider.overrideWith(GameSession.new)],
      );
      addTearDown(session.dispose);
      session.read(gameSessionProvider.notifier).currentState = state.copyWith(
        harvests: [
          {
            'id': 'stored-harvest',
            'strainId': 'amber_drift',
            'stage': 'stored',
            'storedWeightGrams': 55.0,
          },
        ],
      );
      final cues = <AudioCue>[];
      var backed = false;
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
                body: DisposalScreen(
                  onBack: () => backed = true,
                  onPlayAudio: cues.add,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('disposal-runtime-fallback')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('disposal-open')), findsOneWidget);
      await tester.tap(find.byKey(const Key('disposal-open')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Überschussentsorgung'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('disposal-confirm')));
      await tester.pumpAndSettle();

      final saved =
          session.read(gameSessionProvider)!.harvests.single!
              as Map<String, Object?>;
      expect(saved['storedWeightGrams'], closeTo(50, 0.001));
      expect(saved['surplusDisposed'], isTrue);
      expect(cues, [AudioCue.uiConfirm]);
      expect(find.byKey(const Key('disposal-open')), findsNothing);

      await tester.tap(find.byKey(const Key('disposal-back')));
      expect(backed, isTrue);
    },
  );
}
