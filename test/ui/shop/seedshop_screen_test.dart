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

  testWidgets(
    'keeps the initial walker above the offers sheet',
    (tester) async {
      final initialState = GameState.initial(
        nowUtc: DateTime.utc(2026),
        rng: SeededRng(1),
      );
      final container = ProviderContainer(
        overrides: [gameSessionProvider.overrideWith(GameSession.new)],
      );
      addTearDown(container.dispose);
      container.read(gameSessionProvider.notifier).currentState = initialState;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final viewport in [
        const Size(960, 540),
        const Size(2402, 1082),
      ]) {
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
              home: SeedshopScreen(onBack: () {}, animateScene: false),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();

        final walker = tester.getRect(
          find.byKey(const Key('walker-character-layer')),
        );
        final sheet = tester.getRect(
          find.byKey(const Key('seedshop-offers-sheet')),
        );
        expect(
          walker.bottom,
          lessThanOrEqualTo(sheet.top),
          reason: 'Walker must remain above the offers sheet at $viewport.',
        );
        expect(
          find.byKey(const Key('s02-l3-occlusion-airlock_door_frame_left')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('s02-l3-occlusion-airlock_door_frame_right')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('s02-l3-occlusion-mother_table_front')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        final airlock = find.byKey(const Key('s02-hotspot-airlock'));
        expect(airlock, findsOneWidget);
        await tester.tap(airlock);
        await tester.pump();
        expect(find.byKey(const Key('s02-l1-cleanplate')), findsNothing);
        expect(find.byKey(const Key('s02-l0-showroom')), findsOneWidget);

        await tester.tap(airlock);
        await tester.pump();
        expect(find.byKey(const Key('s02-l1-cleanplate')), findsOneWidget);
      }
    },
  );
}
