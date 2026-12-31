import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/tent_interior_stage.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

const _viewports = <Size>[Size(960, 540), Size(2402, 1082)];

void _setViewport(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
}

void _expectAccessibleTarget(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  expect(tester.getSize(finder).width, greaterThanOrEqualTo(48));
  expect(tester.getSize(finder).height, greaterThanOrEqualTo(48));
  final semantics = tester.getSemantics(finder).getSemanticsData();
  final accessibleLabel = semantics.label.trim().isNotEmpty
      ? semantics.label
      : semantics.tooltip;
  expect(accessibleLabel.trim(), isNotEmpty);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'city map destination hotspots meet the touch and semantics contract',
    (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      try {
        for (final viewport in _viewports) {
          _setViewport(tester, viewport);
          await tester.pumpWidget(
            MaterialApp(
              home: CityMapScreen(
                sceneLabels: const {
                  SceneId.s01Growshop: 'Growshop',
                  SceneId.s02Seedshop: 'Seedshop',
                  SceneId.s03Wohnzimmer: 'Wohnzimmer',
                  SceneId.s08Stadtpark: 'Stadtpark',
                },
                currentScene: SceneId.s03Wohnzimmer,
                title: 'Stadtkarte',
                onSelect: (_) {},
              ),
            ),
          );
          await tester.pumpAndSettle();

          for (final scene in [
            SceneId.s01Growshop,
            SceneId.s02Seedshop,
            SceneId.s03Wohnzimmer,
            SceneId.s08Stadtpark,
          ]) {
            _expectAccessibleTarget(
              tester,
              find.byKey(Key('city-map-destination-${scene.name}')),
            );
          }
          expect(tester.takeException(), isNull);
        }
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'seedshop airlock hotspot meets the touch and semantics contract',
    (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      try {
        final container = ProviderContainer(
          overrides: [gameSessionProvider.overrideWith(GameSession.new)],
        );
        addTearDown(container.dispose);
        container.read(gameSessionProvider.notifier).currentState =
            GameState.initial(nowUtc: DateTime.utc(2026), rng: SeededRng(1));

        for (final viewport in _viewports) {
          _setViewport(tester, viewport);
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
          final airlockFinder = find.byKey(const Key('s02-hotspot-airlock'));
          await tester.pump();
          for (var i = 0; i < 40 && airlockFinder.evaluate().isEmpty; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            await tester.pump();
          }

          _expectAccessibleTarget(tester, airlockFinder);
          expect(tester.takeException(), isNull);
        }
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'tent entry and all five zones meet the touch and semantics contract',
    (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      try {
        for (final viewport in _viewports) {
          _setViewport(tester, viewport);
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: TentInteriorStage(
                    key: ValueKey<Size>(viewport),
                    onZoneSelected: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          _expectAccessibleTarget(tester, find.byKey(const Key('tent-open')));
          await tester.tap(find.byKey(const Key('tent-open')));
          await tester.pumpAndSettle();

          for (final zone in TentZone.values) {
            _expectAccessibleTarget(
              tester,
              find.byKey(Key('tent-zone-${zone.name}')),
            );
          }
          _expectAccessibleTarget(tester, find.byKey(const Key('tent-close')));
          expect(tester.takeException(), isNull);
        }
      } finally {
        semantics.dispose();
      }
    },
  );
}
