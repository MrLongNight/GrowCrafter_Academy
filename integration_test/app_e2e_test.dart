import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/e2e_harness.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final activeScenarios = resolveE2eScenarios();
  late AssetRegistry registry;
  late AppLocalizations l10n;

  setUpAll(() async {
    await enforceLandscapeOrientation();
    registry = await AssetRegistry.loadFromBundle(rootBundle);
    l10n = lookupAppLocalizations(const Locale('de'));
  });

  Future<void> runScenario(
    String scenarioId,
    Future<List<String>> Function() body,
  ) async {
    final watch = Stopwatch()..start();
    try {
      final shots = await body();
      watch.stop();
      logE2eScenarioResult(
        scenarioId: scenarioId,
        passed: true,
        durationMs: watch.elapsedMilliseconds,
        screenshots: shots,
      );
    } on Object catch (error) {
      watch.stop();
      logE2eScenarioResult(
        scenarioId: scenarioId,
        passed: false,
        durationMs: watch.elapsedMilliseconds,
        screenshots: const [],
        error: '$error',
      );
      rethrow;
    }
  }

  if (activeScenarios.contains('01_city_map')) {
    testWidgets('e2e:01_city_map', (tester) async {
      await runScenario('01_city_map', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        SceneId? selected;
        await tester.pumpWidget(
          wrapE2eApp(
            container,
            CityMapScreen(
              sceneLabels: {
                SceneId.s01Growshop: l10n.world_scene_growshop,
                SceneId.s02Seedshop: l10n.world_scene_seedshop,
                SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
                SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
                SceneId.s08Stadtpark: l10n.world_scene_city_park,
              },
              currentScene: SceneId.s03Wohnzimmer,
              title: l10n.world_hud_navigation_title,
              backLabel: l10n.age_gate_back,
              onSelect: (scene) => selected = scene,
            ),
          ),
        );
        await waitForE2eFinder(
          tester,
          find.byKey(const Key('city-map-destination-s01Growshop')),
        );
        await takeAndroidScreenshot(binding, tester, '01_city_map/01_initial');
        await tester.tap(
          find.byKey(const Key('city-map-destination-s01Growshop')),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(selected, SceneId.s01Growshop);
        return const ['01_city_map/01_initial.png'];
      });
    });
  }

  if (activeScenarios.contains('02_s01_growshop')) {
    testWidgets('e2e:02_s01_growshop', (tester) async {
      await runScenario('02_s01_growshop', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          wrapE2eApp(
            container,
            DmiGrowshopScreen(
              variationSeed: 42,
              onBack: () {},
              onOpenMap: () {},
              onOpenGrowLink: () {},
              onOpenSettings: () {},
              onOpenSeedshop: () {},
            ),
          ),
        );
        await waitForE2eFinder(
          tester,
          find.byKey(const Key('s01-growshop-stage')),
        );
        await takeAndroidScreenshot(
          binding,
          tester,
          '02_s01_growshop/01_stage',
        );
        expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
        return const ['02_s01_growshop/01_stage.png'];
      });
    });
  }

  if (activeScenarios.contains('03_s02_seedshop')) {
    testWidgets('e2e:03_s02_seedshop', (tester) async {
      await runScenario('03_s02_seedshop', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          wrapE2eApp(
            container,
            SeedshopScreen(variationSeed: 42, onBack: () {}),
          ),
        );
        await waitForE2eFinder(
          tester,
          find.byKey(const Key('seedshop-walker')),
        );
        await takeAndroidScreenshot(
          binding,
          tester,
          '03_s02_seedshop/01_stage',
        );

        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        sheet.controller!.jumpTo(0.82);
        await tester.pump(const Duration(milliseconds: 300));
        await takeAndroidScreenshot(
          binding,
          tester,
          '03_s02_seedshop/02_offers_expanded',
        );

        expect(
          find.byKey(const Key('seedshop-item-seed_t1_01')),
          findsOneWidget,
        );
        return const [
          '03_s02_seedshop/01_stage.png',
          '03_s02_seedshop/02_offers_expanded.png',
        ];
      });
    });
  }

  if (activeScenarios.contains('04_s03_wohnzimmer')) {
    testWidgets('e2e:04_s03_wohnzimmer', (tester) async {
      await runScenario('04_s03_wohnzimmer', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        var mapTapped = false;
        await tester.pumpWidget(
          wrapE2eApp(
            container,
            WorldStageScreen(
              registry: registry,
              scene: SceneId.s03Wohnzimmer,
              coins: 1250,
              nowUtc: e2eFixedNowUtc,
              speedLabel: '1×',
              labels: WorldStageLabels(
                scenes: {SceneId.s03Wohnzimmer: l10n.world_scene_living_room},
                mapShortcut: l10n.world_hud_map,
                coins: l10n.debug_menu_coins,
                time: l10n.world_hud_time('').replaceAll(': ', ''),
                backpack: l10n.world_hud_backpack,
                phone: l10n.world_hud_phone,
                settings: l10n.world_hud_settings,
                tablet: l10n.world_hud_tablet,
                notebook: l10n.world_hud_notebook,
                bedroomDoor: l10n.world_hud_bedroom_door,
                apartmentDoor: l10n.world_hud_apartment_door,
                startShift: l10n.world_hud_start_shift,
                disposeSurplus: l10n.world_hud_dispose_surplus,
                navigationTitle: l10n.world_hud_navigation_title,
                back: l10n.age_gate_back,
                character: l10n.world_hud_character,
                livingRoom: l10n.world_scene_living_room,
                jobWarehouse: l10n.world_scene_job_warehouse,
                disposalStation: l10n.world_scene_disposal_station,
                assetFallback: l10n.world_hud_asset_fallback,
              ),
              onOpenMap: () => mapTapped = true,
              onNavigate: (_) {},
              onOpenAcademy: () {},
              onOpenJournal: () {},
              onOpenBackpack: () {},
              onOpenGrowLink: () {},
              onOpenSettings: () {},
              onOpenGrowRoom: () {},
            ),
          ),
        );
        await waitForE2eFinder(tester, find.byKey(const Key('world-hud-map')));
        await takeAndroidScreenshot(
          binding,
          tester,
          '04_s03_wohnzimmer/01_living_room',
        );
        await tester.tap(find.byKey(const Key('world-hud-map')));
        await tester.pump(const Duration(milliseconds: 150));
        expect(mapTapped, isTrue);
        return const ['04_s03_wohnzimmer/01_living_room.png'];
      });
    });
  }

  if (activeScenarios.contains('05_s04_grow_room')) {
    testWidgets('e2e:05_s04_grow_room', (tester) async {
      await runScenario('05_s04_grow_room', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          wrapE2eApp(container, GrowRoomScreen(onOpenHarvest: () {})),
        );
        await tester.pump(const Duration(milliseconds: 500));
        await takeAndroidScreenshot(
          binding,
          tester,
          '05_s04_grow_room/01_tent',
        );
        expect(find.byType(GrowRoomScreen), findsOneWidget);
        return const ['05_s04_grow_room/01_tent.png'];
      });
    });
  }

  if (activeScenarios.contains('06_academy')) {
    testWidgets('e2e:06_academy', (tester) async {
      await runScenario('06_academy', () async {
        final container = createE2eContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          wrapE2eApp(container, AcademyScreen(onBack: () {})),
        );
        await waitForE2eFinder(
          tester,
          find.byKey(const Key('academy-track-T1')),
        );
        await takeAndroidScreenshot(binding, tester, '06_academy/01_tracks');
        expect(find.byKey(const Key('academy-track-T1')), findsOneWidget);
        return const ['06_academy/01_tracks.png'];
      });
    });
  }
}
