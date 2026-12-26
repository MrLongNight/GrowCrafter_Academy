import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart'
    as scene_layout;
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/seedshop_scene_stage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late final AssetRegistry manifestRegistry;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    manifestRegistry = await AssetRegistry.loadFromBundle();
  });

  group('AssetRegistry', () {
    test('loads approved S01_growshop and S02_seedshop assets', () {
      final registry = manifestRegistry;
      expect(registry.schemaVersion, 3);
      expect(registry.entriesForScene('S01_growshop'), hasLength(298));
      expect(registry.entriesForScene('S02_seedshop'), hasLength(124));

      final cleanplate = registry.findSceneFile(
        'S01_growshop',
        'cleanplate_full.webp',
      );
      expect(cleanplate, isNotNull);
      expect(cleanplate!.layer, 'l1_base');
      expect(cleanplate.isApproved, isTrue);

      final s02Cleanplate = registry.findSceneFile(
        'S02_seedshop',
        'cleanplate_full.webp',
      );
      expect(s02Cleanplate, isNotNull);
      expect(s02Cleanplate!.layer, 'l1_base');

      final shopkeeperFrames = registry.findAnimationFrames(
        'S01_growshop',
        'shopkeeper_upper_idle_trans_f',
      );
      expect(shopkeeperFrames, hasLength(8));

      final fanFrames = registry.findAnimationFrames(
        'S02_seedshop',
        'clip_fan_loop_trans_f',
      );
      expect(fanFrames, hasLength(6));

      final ceilingLight = registry.findSceneFile(
        'S01_growshop',
        'lights_ceiling_on_full.webp',
      );
      expect(ceilingLight?.blendMode, 'screen');
      expect(ceilingLight?.layer, 'l4_fx_light');

      final livingRoomCleanplate = registry.findSceneFile(
        'S03_wohnzimmer',
        'cleanplate_full.webp',
      );
      expect(registry.entriesForScene('S03_wohnzimmer'), hasLength(294));
      expect(livingRoomCleanplate, isNotNull);
      expect(livingRoomCleanplate!.isApproved, isTrue);
      expect(
        registry.entriesForScene('S04_schlafzimmer_growzelt'),
        hasLength(89),
      );
      expect(registry.entriesForScene('S08_stadtpark'), hasLength(163));
      final parkCleanplate = registry.findSceneFile(
        'S08_stadtpark',
        'cleanplate_full.webp',
      );
      expect(parkCleanplate, isNotNull);
      expect(parkCleanplate!.isApproved, isTrue);
    });

    test('indexes all S10 WebPs as pending and bundles their files', () async {
      final registry = await AssetRegistry.loadFromBundle();
      final pending = registry.pendingEntriesForScene('S10_entsorgung');
      expect(pending, hasLength(133));
      expect(registry.entriesForScene('S10_entsorgung'), isEmpty);
      expect(
        pending.every((entry) => entry.status == 'qa_pending_review'),
        isTrue,
      );

      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundledPaths = assetManifest.listAssets().toSet();
      for (final entry in pending) {
        expect(bundledPaths, contains(entry.file));
      }
    });

    test('bundles every approved scene asset and the city map artwork', () async {
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundledPaths = assetManifest.listAssets().toSet();
      final approvedSceneEntries = manifestRegistry.entries.where(
        (entry) => entry.isApproved && entry.sceneId != null,
      );

      for (final entry in approvedSceneEntries) {
        expect(
          bundledPaths,
          contains(entry.file),
          reason:
              'Approved scene asset is missing from the APK bundle: ${entry.file}',
        );
      }

      expect(
        bundledPaths,
        contains('game_assets/scenes/city_map/l1_base/city_master.webp'),
      );
    });
  });

  group('S02_seedshop layout config', () {
    test(
      'parses scene metadata and resolves every pooled runtime reference',
      () async {
        final layout = await scene_layout.SceneLayoutConfig.loadFromBundle(
          scene_layout.SceneLayoutConfig.seedshopAssetPath,
        );
        final registry = await AssetRegistry.loadFromBundle();

        expect(layout.sceneId, 'S02_seedshop');
        expect(layout.slots, hasLength(37));
        expect(layout.clips, hasLength(7));
        expect(layout.foregroundOcclusionCrops, hasLength(5));
        expect(layout.fxPresets, hasLength(4));

        final cellReferences = <String>[];
        final clipReferences = <String>{};
        for (final slot in layout.slots) {
          for (final reference in slot.pool) {
            if (reference.startsWith('cell:')) {
              cellReferences.add(reference);
            } else if (reference.startsWith('clip:')) {
              clipReferences.add(reference);
            }
            final resolved = layout.resolveReference(reference, registry);
            expect(
              resolved,
              isNotEmpty,
              reason: 'Unresolved S02 reference in ${slot.slotId}: $reference',
            );
            for (final entry in resolved) {
              expect(entry.file, isNotEmpty);
            }
          }
        }
        expect(cellReferences, hasLength(111));
        expect(clipReferences, hasLength(7));

        final placements = layout.selectPlacements(
          registry: registry,
          seed: 42,
          demoTentOpen: false,
        );
        expect(
          placements.any(
            (placement) =>
                placement.slot.slotId == 'furniture_hires_variant_backup',
          ),
          isFalse,
        );

        final door = layout.slotById('cellar_airlock_door')!;
        expect(
          door.maxSpriteWidthFor('cell:airlock_door_states:r0_c0'),
          550,
        );
        expect(
          door.maxSpriteHeightFor('cell:airlock_door_states:r0_c0'),
          720,
        );
        final hygiene = layout.slotById('wall_lab_coat_rack')!;
        expect(
          hygiene.maxSpriteWidthFor('cell:hygiene_station_m:r0_c0'),
          416,
        );
        expect(
          hygiene.maxSpriteHeightFor('cell:hygiene_station_m:r0_c0'),
          320,
        );
        final cat = layout.slotById('cat_airlock_threshold')!;
        expect(cat.maxSpriteWidthFor('clip:cat_peek_airlock'), 260);
        expect(cat.maxSpriteHeightFor('clip:cat_peek_airlock'), 180);
        final tools = layout.slotById('workbench_cloning_tools_left')!;
        expect(tools.maxSpriteWidthFor('cell:cloning_tools_xs:r0_c0'), 120);
        expect(tools.maxSpriteHeightFor('cell:cloning_tools_xs:r0_c0'), 90);
        final mother = layout.slotById('mother_slot_01')!;
        expect(
          mother.maxSpriteWidthFor('cell:mother_plants_set_a:r0_c0'),
          550,
        );
        expect(
          mother.maxSpriteHeightFor('cell:mother_plants_set_a:r0_c0'),
          720,
        );
      },
    );
  });

  group('Scene layout metadata', () {
    test(
      'resolves every S02 cell and clip reference from runtime assets',
      () async {
        final layout = await scene_layout.SceneLayoutConfig.loadFromBundle(
          'game_assets/scenes/S02_seedshop/S02_seedshop_layout.json',
        );

        expect(layout.sceneId, 'S02_seedshop');
        expect(layout.slots, isNotEmpty);
        for (final slot in layout.slots) {
          for (final reference in slot.pool) {
            final resolved = layout.resolveReference(
              reference,
              manifestRegistry,
            );
            expect(
              resolved,
              isNotEmpty,
              reason:
                  'Unresolved S02 slot reference ${slot.slotId}: $reference',
            );
          }
        }
      },
    );
  });

  group('SceneViewport & SceneManager', () {
    test(
      'preserves 16:9 aspect ratio in landscape and portrait containers',
      () {
        final wide = SceneViewport.fitReferenceRect(const Size(2400, 1080));
        expect(wide.width, closeTo(1920, 0.01));
        expect(wide.height, closeTo(1080, 0.01));
        expect(wide.left, closeTo(240, 0.01));

        final tall = SceneViewport.fitReferenceRect(const Size(960, 1080));
        expect(tall.width, closeTo(960, 0.01));
        expect(tall.height, closeTo(540, 0.01));
        expect(tall.top, closeTo(270, 0.01));

        expect(SceneViewport.fitReferenceRect(Size.zero), Rect.zero);
      },
    );

    test('marks residential and shopping streets as transition-only', () {
      expect(SceneId.s05Stadtstrasse01.isTransitionOnly, isTrue);
      expect(SceneId.s06Stadtstrasse02.isTransitionOnly, isTrue);
      expect(SceneId.s01Growshop.isTransitionOnly, isFalse);
      expect(SceneId.s03Wohnzimmer.isTransitionOnly, isFalse);
    });

    test('tracks scene transitions and day periods deterministically', () {
      final manager = SceneManager();
      expect(manager.activeScene, SceneId.s03Wohnzimmer);
      expect(manager.transitionTo(SceneId.s01Growshop), isTrue);
      expect(manager.transitionTo(SceneId.s01Growshop), isFalse);
      expect(manager.activeScene, SceneId.s01Growshop);

      expect(SceneManager.dayPeriodForHour(10), SceneDayPeriod.day);
      expect(SceneManager.dayPeriodForHour(19), SceneDayPeriod.evening);
      expect(SceneManager.dayPeriodForHour(23), SceneDayPeriod.night);
      expect(SceneManager.dayPeriodForHour(3), SceneDayPeriod.night);
    });

    test('exposes scene availability and prevents unavailable navigation', () {
      final manager = SceneManager();

      expect(
        manager.statusFor(SceneId.s08Stadtpark),
        SceneRuntimeStatus.playable,
      );
      expect(manager.canEnter(SceneId.s08Stadtpark), isTrue);
      expect(
        manager.statusFor(SceneId.s05Stadtstrasse01),
        SceneRuntimeStatus.transition,
      );
      expect(manager.statusFor(SceneId.s07Balkon), SceneRuntimeStatus.locked);
      expect(manager.statusFor(SceneId.s09JobLager), SceneRuntimeStatus.locked);
      expect(
        manager.statusFor(SceneId.s10Entsorgung),
        SceneRuntimeStatus.locked,
      );
      expect(manager.transitionTo(SceneId.s07Balkon), isFalse);
      expect(manager.transitionTo(SceneId.s08Stadtpark), isTrue);
      expect(manager.activeScene, SceneId.s08Stadtpark);

      final missing = SceneManager(
        sceneStatuses: const {
          SceneId.s08Stadtpark: SceneRuntimeStatus.assetsMissing,
        },
      );
      expect(missing.canEnter(SceneId.s08Stadtpark), isFalse);
      expect(missing.transitionTo(SceneId.s08Stadtpark), isFalse);
    });
  });

  group('GrowshopSceneStage', () {
    testWidgets('renders S01 layers and triggers interactive hotspots', (
      tester,
    ) async {
      final registry = manifestRegistry;
      var tentsTapped = false;
      var counterTapped = false;
      var seedshopTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                height: 360,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GrowshopSceneStage(
                      registry: registry,
                      hourOfDay: 14,
                      animate: false,
                      catalogueLabel: 'Counter',
                      tentsLabel: 'Tents',
                      seedshopLabel: 'Seedshop',
                      onTapCatalogue: () => counterTapped = true,
                      onTapTents: () => tentsTapped = true,
                      onTapSeedshop: () => seedshopTapped = true,
                    ),
                    IgnorePointer(
                      child: GrowshopSceneForeground(
                        registry: registry,
                        hourOfDay: 14,
                        animate: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(find.byKey(const Key('s01-l0-sky')), findsOneWidget);
      expect(find.byKey(const Key('s01-l1-cleanplate')), findsOneWidget);
      expect(find.byKey(const Key('s01-l2-tent-demo')), findsOneWidget);
      expect(find.byKey(const Key('s01-l2-shopkeeper-body')), findsOneWidget);
      expect(find.byKey(const Key('s01-l4-ceiling-light')), findsOneWidget);
      expect(
        find.byKey(const Key('s01-l4-window-weather-light')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('s01-growshop-fallback')), findsNothing);

      await tester.tap(find.byKey(const Key('s01-hotspot-tents')));
      await tester.tap(find.byKey(const Key('s01-hotspot-terminal')));
      await tester.tap(find.byKey(const Key('s01-hotspot-seedshop')));
      await tester.pump();

      expect(tentsTapped, isTrue);
      expect(counterTapped, isTrue);
      expect(seedshopTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders safe fallback when manifest has no S01 assets', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GrowshopSceneStage(
              registry: AssetRegistry.empty,
              hourOfDay: 22,
              animate: false,
              catalogueLabel: 'Counter',
              tentsLabel: 'Tents',
              seedshopLabel: 'Seedshop',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-fallback')), findsOneWidget);
      expect(find.byKey(const Key('s01-l1-cleanplate')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('SeedshopSceneStage', () {
    testWidgets('renders S02 layers and toggles cleanroom/counter close-up', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                child: SeedshopSceneStage(
                  registry: manifestRegistry,
                  animate: false,
                  counterViewLabel: 'Counter closeup',
                  cleanroomViewLabel: 'Back to cleanroom',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s02-seedshop-stage')), findsOneWidget);
      expect(find.byKey(const Key('s02-l0-showroom')), findsOneWidget);
      expect(find.byKey(const Key('s02-l1-cleanplate')), findsOneWidget);
      expect(find.byKey(const Key('s02-l2-mother-plant')), findsOneWidget);
      expect(find.byKey(const Key('s02-l2-fan')), findsOneWidget);
      expect(find.byKey(const Key('s02-l4-veg-led')), findsOneWidget);
      expect(find.byKey(const Key('s02-seedshop-fallback')), findsNothing);

      // Tap viewing window to toggle to counter close-up and back.
      await tester.tap(find.byKey(const Key('s02-hotspot-toggle-view')));
      await tester.pump();
      expect(find.byKey(const Key('s02-l0-counter-closeup')), findsOneWidget);

      await tester.tap(find.byKey(const Key('s02-hotspot-toggle-view')));
      await tester.pump();
      expect(find.byKey(const Key('s02-l1-cleanplate')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders safe fallback when manifest has no S02 assets', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SeedshopSceneStage(
              registry: AssetRegistry.empty,
              animate: false,
              counterViewLabel: 'Counter',
              cleanroomViewLabel: 'Cleanroom',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s02-seedshop-fallback')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
