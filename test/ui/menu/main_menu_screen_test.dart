import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/menu/main_menu_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the official GrowCrafter Academy logo', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainMenuScreen(
            sessionReady: true,
            canExit: false,
            onContinue: (_) {},
            onNewGame: (_) {},
            onOpenGrowRoom: (_) {},
            onOpenSettings: (_) {},
            onExit: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('GrowCrafter Academy Logo'), findsOneWidget);
  });

  testWidgets('continue is enabled only when a game session exists', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainMenuScreen(
            sessionReady: true,
            canExit: false,
            onContinue: (_) {},
            onNewGame: (_) {},
            onOpenGrowRoom: (_) {},
            onOpenSettings: (_) {},
            onExit: () {},
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('menu-continue')))
          .onPressed,
      isNull,
    );

    container
        .read(gameSessionProvider.notifier)
        .currentState = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 13),
      rng: SeededRng(17),
    );
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('menu-continue')))
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('asks before overwriting an existing save', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(gameSessionProvider.notifier)
        .currentState = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 13),
      rng: SeededRng(19),
    );
    var started = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainMenuScreen(
            sessionReady: true,
            canExit: false,
            onContinue: (_) {},
            onNewGame: (_) => started = true,
            onOpenGrowRoom: (_) {},
            onOpenSettings: (_) {},
            onExit: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('menu-new-game')));
    await tester.pumpAndSettle();
    expect(find.text('Neues Spiel starten?'), findsOneWidget);
    expect(started, isFalse);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(started, isFalse);
    await tester.tap(find.byKey(const Key('menu-new-game')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel starten'));
    await tester.pumpAndSettle();
    expect(started, isTrue);
  });
}
