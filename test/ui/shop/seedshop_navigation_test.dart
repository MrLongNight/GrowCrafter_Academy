import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('seedshop airlock and counter hotspots remain accessible', (
    tester,
  ) async {
    final initialState = GameState.initial(
      nowUtc: DateTime.utc(2027),
      rng: SeededRng(23),
    );
    final container = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initialState;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in [const Size(960, 540), const Size(2402, 1082)]) {
      tester.view
        ..physicalSize = viewport
        ..devicePixelRatio = 1;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('de'),
            theme: AcademyTheme.light(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: SeedshopScreen(
              key: ValueKey(viewport),
              onBack: () {},
              animateScene: false,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      final airlock = find.byKey(const Key('s02-hotspot-airlock'));
      final counter = find.byKey(
        const ValueKey<String>('walker-hotspot-seedshop-counter'),
      );
      expect(airlock, findsOneWidget);
      expect(counter, findsOneWidget);
      expect(tester.getRect(airlock).width, greaterThanOrEqualTo(48));
      expect(tester.getRect(airlock).height, greaterThanOrEqualTo(48));
      expect(tester.getRect(counter).width, greaterThanOrEqualTo(48));
      expect(tester.getRect(counter).height, greaterThanOrEqualTo(48));
      expect(
        tester
            .getSemantics(airlock)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      expect(
        tester
            .getSemantics(counter)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );

      await tester.tap(airlock);
      await tester.pump();
      expect(find.byKey(const Key('s02-l1-cleanplate')), findsNothing);
      expect(find.byKey(const Key('s02-l0-showroom')), findsOneWidget);

      await tester.tap(airlock);
      await tester.pump();
      expect(find.byKey(const Key('s02-l1-cleanplate')), findsOneWidget);

      final sheetBefore = tester.getRect(
        find.byKey(const Key('seedshop-offers-sheet')),
      );
      await tester.tap(counter);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      final sheetAfter = tester.getRect(
        find.byKey(const Key('seedshop-offers-sheet')),
      );
      expect(
        sheetAfter.top,
        lessThan(sheetBefore.top),
        reason: 'Arriving at the counter must expand the offers sheet.',
      );
      expect(tester.takeException(), isNull);
    }
  });
}
