import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:material_ui/material_ui.dart';

WorldStageLabels _labels() => const WorldStageLabels(
  scenes: {
    SceneId.s03Wohnzimmer: 'Home',
    SceneId.s09JobLager: 'Warehouse',
    SceneId.s10Entsorgung: 'Disposal',
  },
  mapShortcut: 'Map',
  coins: 'Coins',
  time: 'Time',
  backpack: 'Backpack',
  phone: 'Phone',
  settings: 'Settings',
  tablet: 'Tablet',
  notebook: 'Notebook',
  bedroomDoor: 'Bedroom',
  apartmentDoor: 'Street',
  startShift: 'Start shift',
  disposeSurplus: 'Dispose surplus',
  navigationTitle: 'Destinations',
  back: 'Back',
  character: 'Player',
  livingRoom: 'Living room',
  jobWarehouse: 'Warehouse',
  disposalStation: 'Disposal',
  assetFallback: 'Artwork pending',
);


class _OnePixelBundle extends CachingAssetBundle {
  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/lS8AAAAASUVORK5CYII=',
  );

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(_png);
}

AssetRegistry _cityRegistry({
  required String sceneId,
  required String skySceneId,
  required String lightFile,
}) => AssetRegistry(
  schemaVersion: 3,
  entries: [
    AssetManifestEntry(
      id: 'cleanplate',
      file: 'game_assets/runtime/scenes/$sceneId/l1_base/cleanplate_full.webp',
      status: 'approved',
      role: 'scene',
      sha256: 'cleanplate',
    ),
    AssetManifestEntry(
      id: 'sky',
      file: 'game_assets/runtime/scenes/$skySceneId/l0_behind/sky_day_full.webp',
      status: 'approved',
      role: 'scene',
      sha256: 'sky',
    ),
    AssetManifestEntry(
      id: 'light',
      file: 'game_assets/runtime/scenes/$sceneId/l4_fx_light/$lightFile',
      status: 'approved',
      role: 'scene',
      sha256: 'light',
      blendMode: 'screen',
    ),
  ],
);

void main() {
  test('scene IDs exactly match the canonical MVP registry', () {
    expect(SceneId.values.map((scene) => scene.folderName), [
      'S01_growshop',
      'S02_seedshop',
      'S03_wohnzimmer',
      'S04_schlafzimmer_growzelt',
      'S05_stadtstrasse_01',
      'S06_stadtstrasse_02',
      'S07_balkon',
      'S08_stadtpark',
      'S09_job_lager',
      'S10_entsorgung',
    ]);
    expect(SceneManager().activeScene, SceneId.s03Wohnzimmer);
  });

  testWidgets('home world has a slim HUD without live plant metrics', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldStageScreen(
            registry: AssetRegistry.empty,
            scene: SceneId.s03Wohnzimmer,
            coins: 120,
            nowUtc: DateTime.utc(2026, 12, 16, 12),
            speedLabel: '1×',
            labels: _labels(),
            onNavigate: (_) {},
            onOpenAcademy: () {},
            onOpenJournal: () {},
            onOpenBackpack: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            onOpenGrowRoom: () {},
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('world-hud-coins')), findsOneWidget);
    expect(find.byKey(const Key('world-hud-time')), findsOneWidget);
    expect(find.byKey(const Key('world-hud-backpack')), findsOneWidget);
    expect(find.byKey(const Key('world-hud-growlink')), findsOneWidget);
    expect(find.byKey(const Key('world-hud-settings')), findsOneWidget);
    expect(find.textContaining('Health'), findsNothing);
    expect(find.textContaining('Moisture'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'surplus disposal remains unavailable until over the legal limit',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 960,
            height: 540,
            child: WorldStageScreen(
              registry: AssetRegistry.empty,
              scene: SceneId.s10Entsorgung,
              coins: 0,
              nowUtc: DateTime.utc(2026, 12, 16, 12),
              speedLabel: '1×',
              labels: _labels(),
              onNavigate: (_) {},
              onOpenAcademy: () {},
              onOpenJournal: () {},
              onOpenBackpack: () {},
              onOpenGrowLink: () {},
              onOpenSettings: () {},
              onDisposeSurplus: () {},
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey<String>('walker-hotspot-dispose-surplus')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('surplus disposal hotspot activates when the save exceeds 50 g', (
    tester,
  ) async {
    var disposed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldStageScreen(
            registry: AssetRegistry.empty,
            scene: SceneId.s10Entsorgung,
            coins: 0,
            nowUtc: DateTime.utc(2026, 12, 16, 12),
            speedLabel: '1×',
            labels: _labels(),
            onNavigate: (_) {},
            onOpenAcademy: () {},
            onOpenJournal: () {},
            onOpenBackpack: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            canDisposeSurplus: true,
            onDisposeSurplus: () => disposed = true,
          ),
        ),
      ),
    );

    final hotspot = find.byKey(
      const ValueKey<String>('walker-hotspot-dispose-surplus'),
    );
    expect(hotspot, findsOneWidget);
    await tester.tap(hotspot);
    await tester.pumpAndSettle();

    expect(disposed, isTrue);
    expect(tester.takeException(), isNull);
  });


  testWidgets('residential street composes the time-of-day sky behind its cleanplate', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _OnePixelBundle(),
        child: MaterialApp(
          home: SizedBox(
            width: 960,
            height: 540,
            child: WorldSceneStages(
              registry: _cityRegistry(
                sceneId: 'S05_stadtstrasse_01',
                skySceneId: 'S05_stadtstrasse_01',
                lightFile: 'sunbeams_morning_full.webp',
              ),
              scene: SceneId.s05Stadtstrasse01,
              hourOfDay: 8,
              labels: const WorldSceneLabels(
                livingRoom: 'Home',
                jobWarehouse: 'Warehouse',
                disposalStation: 'Disposal',
                assetFallback: 'Pending',
                tablet: 'Tablet',
                notebook: 'Notebook',
                bedroomDoor: 'Bedroom',
                apartmentDoor: 'Street',
                startShift: 'Start',
                disposeSurplus: 'Dispose',
              ),
            ),
          ),
        ),
      ),
    );

    final sky = tester.widget<Image>(find.byKey(const Key('world-stage-sky')));
    final base = tester.widget<Image>(
      find.byKey(const Key('world-stage-cleanplate')),
    );
    final light = tester.widget<Image>(
      find.byKey(const Key('world-stage-light')),
    );
    expect((sky.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l0_behind/sky_day_full.webp');
    expect((base.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l1_base/cleanplate_full.webp');
    expect((light.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l4_fx_light/sunbeams_morning_full.webp');
    expect(tester.takeException(), isNull);
  });

  testWidgets('city park reuses the approved shopping-street sky assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _OnePixelBundle(),
        child: MaterialApp(
          home: SizedBox(
            width: 960,
            height: 540,
            child: WorldSceneStages(
              registry: _cityRegistry(
                sceneId: 'S08_stadtpark',
                skySceneId: 'S06_stadtstrasse_02',
                lightFile: 'park_lamps_dusk_night_full.webp',
              ),
              scene: SceneId.s08Stadtpark,
              hourOfDay: 20,
              labels: const WorldSceneLabels(
                livingRoom: 'Home',
                jobWarehouse: 'Warehouse',
                disposalStation: 'Disposal',
                assetFallback: 'Pending',
                tablet: 'Tablet',
                notebook: 'Notebook',
                bedroomDoor: 'Bedroom',
                apartmentDoor: 'Street',
                startShift: 'Start',
                disposeSurplus: 'Dispose',
              ),
            ),
          ),
        ),
      ),
    );

    final sky = tester.widget<Image>(find.byKey(const Key('world-stage-sky')));
    final light = tester.widget<Image>(
      find.byKey(const Key('world-stage-light')),
    );
    expect((sky.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S06_stadtstrasse_02/l0_behind/sky_evening_full.webp');
    expect((light.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S08_stadtpark/l4_fx_light/park_lamps_dusk_night_full.webp');
    expect(tester.takeException(), isNull);
  });

  testWidgets('world scenes use a safe comic fallback without approved art', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneStages(
            registry: AssetRegistry.empty,
            scene: SceneId.s03Wohnzimmer,
            hourOfDay: 12,
            labels: const WorldSceneLabels(
              livingRoom: 'Home',
              jobWarehouse: 'Warehouse',
              disposalStation: 'Disposal',
              assetFallback: 'Pending',
              tablet: 'Tablet',
              notebook: 'Notebook',
              bedroomDoor: 'Bedroom',
              apartmentDoor: 'Street',
              startShift: 'Start',
              disposeSurplus: 'Dispose',
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
