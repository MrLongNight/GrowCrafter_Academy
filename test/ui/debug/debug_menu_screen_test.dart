import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/debug/debug_menu_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  testWidgets('hides all debug controls when isDebugBuild is false', (
    tester,
  ) async {
    final state = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 15, 12),
      rng: SeededRng(42),
    );
    await tester.pumpWidget(
      wrap(
        DebugMenuScreen(
          isDebugBuild: false,
          state: state,
          onAdvanceTime: (_) {},
          onAddCoins: (_) {},
          onUnlockMvpCore: () {},
          onAdvancePlantStage: () {},
          readRecentLogs: () => const ['[INFO] secret'],
        ),
      ),
    );

    expect(
      find.byKey(const Key('debug-unavailable-placeholder')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('debug-state-card')), findsNothing);
    expect(find.byKey(const Key('debug-actions-card')), findsNothing);
    expect(find.byKey(const Key('debug-advance-1h')), findsNothing);
    expect(find.byKey(const Key('debug-add-coins-500')), findsNothing);
    expect(find.byKey(const Key('debug-save-json-tile')), findsNothing);
    expect(find.byKey(const Key('debug-logs-card')), findsNothing);
  });

  testWidgets('triggers debug callbacks and renders state/logs in debug mode', (
    tester,
  ) async {
    final state = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 15, 12),
      rng: SeededRng(77),
    );
    final advances = <Duration>[];
    var addedCoins = 0;
    var unlockedCore = 0;
    var advancedStage = 0;
    var openedCharacterEditor = 0;

    await tester.pumpWidget(
      wrap(
        DebugMenuScreen(
          state: state,
          onAdvanceTime: advances.add,
          onAddCoins: (v) => addedCoins += v,
          onUnlockMvpCore: () => unlockedCore++,
          onAdvancePlantStage: () => advancedStage++,
          onOpenCharacterEditor: () => openedCharacterEditor++,
          readRecentLogs: () => const ['[INFO] test log entry'],
        ),
      ),
    );

    expect(find.byKey(const Key('debug-state-card')), findsOneWidget);
    expect(find.text('500'), findsOneWidget);

    await tester.tap(find.byKey(const Key('debug-advance-1h')));
    await tester.tap(find.byKey(const Key('debug-advance-1d')));
    await tester.tap(find.byKey(const Key('debug-advance-7d')));
    await tester.tap(find.byKey(const Key('debug-add-coins-500')));
    await tester.tap(find.byKey(const Key('debug-unlock-mvp-core')));
    await tester.tap(find.byKey(const Key('debug-advance-plant-stage')));
    await tester.tap(find.byKey(const Key('debug-open-c01-editor')));
    await tester.pump();

    expect(advances, const [
      Duration(hours: 1),
      Duration(days: 1),
      Duration(days: 7),
    ]);
    expect(addedCoins, 500);
    expect(unlockedCore, 1);
    expect(advancedStage, 1);
    expect(openedCharacterEditor, 1);

    await tester.ensureVisible(find.byKey(const Key('debug-recent-logs')));
    expect(find.text('[INFO] test log entry'), findsOneWidget);
  });
}
