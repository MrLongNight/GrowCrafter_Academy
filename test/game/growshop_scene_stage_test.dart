import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart'
    as scene_layout;
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late final AssetRegistry registry;
  late final scene_layout.SceneLayoutConfig layout;

  setUpAll(() async {
    registry = await AssetRegistry.loadFromBundle();
    layout = await scene_layout.SceneLayoutConfig.loadFromBundle(
      scene_layout.SceneLayoutConfig.assetPath,
    );
  });

  test('S01 exterior traffic keeps its configured perspective scale', () {
    final vehicles = layout.movingTracks.singleWhere(
      (track) => track.trackId == 'street_vehicles',
    );
    final pedestrians = layout.movingTracks.singleWhere(
      (track) => track.trackId == 'sidewalk_pedestrians',
    );

    expect(vehicles.scale, 0.62);
    expect(pedestrians.scale, 0.58);
  });

  test('S01 sprite bottom padding retains measured source values', () {
    expect(s01SpriteBottomPadFraction('cat_sleep_trans_f01.webp'), 24 / 180);
    expect(
      s01SpriteBottomPadFraction('cat_wake_greet_trans_f01.webp'),
      23 / 180,
    );
    expect(s01SpriteBottomPadFraction('shelf_set_a_01_trans.webp'), 16 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_a_07_trans.webp'), 30 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_a_09_trans.webp'), 29 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_01_trans.webp'), 23 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_03_trans.webp'), 20 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_05_trans.webp'), 20 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_08_trans.webp'), 28 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_09_trans.webp'), 27 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_16_trans.webp'), 27 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_10_trans.webp'), 32 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_15_trans.webp'), 32 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_11_trans.webp'), 18 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_12_trans.webp'), 34 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_13_trans.webp'), 26 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_14_trans.webp'), 21 / 180);
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_idle_trans_f01.webp'),
      42 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_talk_trans_f01.webp'),
      57 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_explain_trans_f01.webp'),
      59 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_react_trans_f01.webp'),
      80 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('door_security_trans_g02_f01.webp'),
      146 / 720,
    );
    expect(
      s01SpriteBottomPadFraction('door_security_trans_g03_f01.webp'),
      195 / 720,
    );
    expect(s01SpriteBottomPadFraction('tent_demo_01_trans.webp'), 0.0);
  });

  test('S01 runtime registry is empty until its assets are restored', () {
    expect(registry.entriesForScene('S01_growshop'), isEmpty);
  });

  testWidgets('S01 stage renders a safe fallback without runtime assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GrowshopSceneStage(
            registry: registry,
            hourOfDay: 14,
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
}
