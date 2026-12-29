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

  testWidgets('S01 stage renders authored slot positions and hotspots', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GrowshopSceneStage(
            registry: registry,
            layoutConfig: layout,
            variationSeed: 42,
            hourOfDay: 14,
            animate: false,
            catalogueLabel: 'Counter',
            tentsLabel: 'Tents',
            seedshopLabel: 'Seedshop',
            onTapCatalogue: () {},
            onTapTents: () {},
            onTapSeedshop: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      layout.resolveReference('asset:order_terminal_wall_trans.webp', registry),
      hasLength(1),
    );
    expect(find.byKey(const Key('s01-hotspot-terminal')), findsOneWidget);
    expect(find.byKey(const Key('s01-hotspot-tents')), findsOneWidget);
    expect(find.byKey(const Key('s01-hotspot-seedshop')), findsOneWidget);
    expect(find.byKey(const Key('s01-l2-wall_order_terminal')), findsOneWidget);
    expect(find.byKey(const Key('s01-l3-ordering-terminal')), findsNothing);
    expect(tester.takeException(), isNull);
  });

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
            registry: AssetRegistry.empty,
            layoutConfig: scene_layout.SceneLayoutConfig.fallback,
            variationSeed: 0,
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
