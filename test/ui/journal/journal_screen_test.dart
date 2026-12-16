import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/journal/journal_sample.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/journal/journal_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final nowUtc = DateTime.utc(2026, 12, 16, 10);

  Widget wrap(ProviderContainer container, Widget home) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: home,
        ),
      );

  testWidgets('renders empty state when journal has no entries', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState =
        GameState.initial(nowUtc: nowUtc, rng: SeededRng(1));

    await tester.pumpWidget(wrap(container, JournalScreen(onBack: () {})));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('journal-empty-state')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders GrowJournal climate samples and action entries', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final initial = GameState.initial(nowUtc: nowUtc, rng: SeededRng(2));
    final journal = GrowJournal(growId: 'grow-1').appendSample(
      JournalSample(
        timeSeconds: 3600,
        moisturePercent: 62,
        temperatureCelsius: 24.5,
        humidityPercent: 55,
        stressPercent: 8,
      ),
    );
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(
          journal: [
            {'recordType': 'growJournal', ...journal.toJson()},
            {'actionType': 'plantSeed', 'atUtc': nowUtc.toIso8601String()},
          ],
        );

    await tester.pumpWidget(wrap(container, JournalScreen(onBack: () {})));
    await tester.pumpAndSettle();

    expect(find.textContaining('24.5 °C'), findsOneWidget);
    expect(find.textContaining('55 % RH'), findsOneWidget);
    expect(find.text('plantSeed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
