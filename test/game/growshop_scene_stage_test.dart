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

    expect(vehicles.scale, greaterThan(0));
    expect(vehicles.scale, lessThanOrEqualTo(1.0));
    expect(pedestrians.scale, greaterThan(0));
    expect(pedestrians.scale, lessThanOrEqualTo(1.0));
  });

  test(
    'S01 sprite bottom padding is zero after v2.12.0 bottom_center anchoring',
    () {
      expect(s01SpriteBottomPadFraction('cat_sleep_trans_f01.webp'), 0.0);
      expect(s01SpriteBottomPadFraction('shelf_set_a_01_trans.webp'), 0.0);
      expect(
        s01SpriteBottomPadFraction('shopkeeper_upper_idle_trans_f01.webp'),
        0.0,
      );
      expect(
        s01SpriteBottomPadFraction('door_security_trans_g02_f01.webp'),
        0.0,
      );
      expect(s01SpriteBottomPadFraction('tent_demo_01_trans.webp'), 0.0);
    },
  );

  test('S01 runtime registry entries are approved when present', () {
    final entries = registry.entriesForScene('S01_growshop');
    if (entries.isNotEmpty) {
      expect(entries.every((e) => e.isApproved), isTrue);
    }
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
