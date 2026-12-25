import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/game/seedshop_scene_stage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AssetRegistry registry;
  late SceneLayoutConfig layout;

  setUpAll(() async {
    registry = await AssetRegistry.loadFromBundle();
    layout = await SceneLayoutConfig.loadFromBundle(
      SceneLayoutConfig.seedshopAssetPath,
    );
  });

  group('SeedshopSceneStage', () {
    testWidgets('renders the data-driven scene composition', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                height: 360,
                child: SeedshopSceneStage(
                  registry: registry,
                  layoutConfig: layout,
                  variationSeed: 42,
                  animate: false,
                  counterViewLabel: 'Counter',
                  cleanroomViewLabel: 'Cleanroom',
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
      final placements = layout.selectPlacements(
        registry: registry,
        seed: 42,
        demoTentOpen: false,
      );
      expect(placements, isNotEmpty);
      for (final placement in placements) {
        expect(
          find.byKey(Key('s02-l2-${placement.slot.slotId}')),
          findsOneWidget,
          reason: 'Missing selected slot ${placement.slot.slotId}',
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the counter close-up toggle in data mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: SeedshopSceneStage(
                registry: registry,
                layoutConfig: layout,
                variationSeed: 7,
                animate: false,
                counterViewLabel: 'Counter',
                cleanroomViewLabel: 'Cleanroom',
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('s02-hotspot-toggle-view')));
      await tester.pump();
      expect(find.byKey(const Key('s02-l0-counter-closeup')), findsOneWidget);
      await tester.tap(find.byKey(const Key('s02-hotspot-toggle-view')));
      await tester.pump();
      expect(find.byKey(const Key('s02-l0-showroom')), findsOneWidget);
    });
  });

  group('SeedshopSceneForeground', () {
    testWidgets('renders L4 light passes and foreground crop layers', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: SeedshopSceneForeground(
                registry: registry,
                layoutConfig: layout,
                variationSeed: 42,
                animate: false,
                playerY: 0.80,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s02-l4-veg-led')), findsOneWidget);
      expect(find.byKey(const Key('s02-l4-propagation-shelf')), findsOneWidget);
      expect(find.byKey(const Key('s02-l4-window-spill')), findsOneWidget);
      for (final cropId in const [
        'mother_table_front',
        'cloning_workbench_front',
        'airlock_door_frame_left',
        'airlock_door_frame_right',
      ]) {
        expect(find.byKey(Key('s02-l3-occlusion-$cropId')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('omits table occlusion below the player footline', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: SeedshopSceneForeground(
                registry: registry,
                layoutConfig: layout,
                variationSeed: 42,
                animate: false,
                playerY: 0.94,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('s02-l3-occlusion-mother_table_front')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('s02-l3-occlusion-cloning_workbench_front')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('s02-l3-occlusion-airlock_door_frame_left')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('s02-l3-occlusion-airlock_door_frame_right')),
        findsOneWidget,
      );
    });

    testWidgets('selects the open-airlock light pass when requested', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: SeedshopSceneForeground(
                registry: registry,
                layoutConfig: layout,
                variationSeed: 42,
                animate: false,
                airlockOpen: true,
                playerY: 0.94,
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('s02-l4-airlock-spill')), findsOneWidget);
      expect(find.byKey(const Key('s02-l4-window-spill')), findsNothing);
    });
  });

  group('s02SpriteBottomPadFraction', () {
    test('returns measured values for the supported sprite families', () {
      expect(
        s02SpriteBottomPadFraction('grow_tables_benches_2x2_01_trans.webp'),
        0.321,
      );
      expect(
        s02SpriteBottomPadFraction('grow_tables_benches_01_trans.webp'),
        0.283,
      );
      expect(
        s02SpriteBottomPadFraction('led_bars_climate_xl_01_trans.webp'),
        0.314,
      );
      expect(
        s02SpriteBottomPadFraction(
          'mother_plants_giant_woody_wind_f1_01_trans.webp',
        ),
        0.222,
      );
      expect(
        s02SpriteBottomPadFraction('mother_plants_set_a_01_trans.webp'),
        0.207,
      );
      expect(
        s02SpriteBottomPadFraction('mother_plants_set_b_01_trans.webp'),
        0.190,
      );
      expect(
        s02SpriteBottomPadFraction('propagation_domes_m_01_trans.webp'),
        0.147,
      );
      expect(
        s02SpriteBottomPadFraction('cellar_cat_sequence_01_trans.webp'),
        0.117,
      );
      expect(s02SpriteBottomPadFraction('unmodified_sprite.webp'), 0.0);
    });
  });
}
