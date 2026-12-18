import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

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
      id: 'sky_day',
      file:
          'game_assets/runtime/scenes/$skySceneId/l0_behind/sky_day_full.webp',
      status: 'approved',
      role: 'scene',
      sha256: 'sky-day',
    ),
    AssetManifestEntry(
      id: 'sky_rain',
      file:
          'game_assets/runtime/scenes/$skySceneId/l0_behind/sky_rain_full.webp',
      status: 'approved',
      role: 'scene',
      sha256: 'sky-rain',
    ),
    if (sceneId == 'S05_stadtstrasse_01' || sceneId == 'S06_stadtstrasse_02')
      AssetManifestEntry(
        id: 'rain_overlay',
        file:
            'game_assets/runtime/scenes/$sceneId/l4_fx_light/${sceneId == 'S05_stadtstrasse_01' ? 'rain_overlay_full.webp' : 'rain_street_fx_full.webp'}',
        status: 'approved',
        role: 'scene',
        sha256: 'rain-overlay',
      ),
    AssetManifestEntry(
      id: 'sky_evening',
      file:
          'game_assets/runtime/scenes/$skySceneId/l0_behind/sky_evening_full.webp',
      status: 'approved',
      role: 'scene',
      sha256: 'sky-evening',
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

WorldSceneLabels _sceneLabels() => const WorldSceneLabels(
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
);

void main() {
  testWidgets(
    'residential street composes the time-of-day sky behind its cleanplate',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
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
              labels: _sceneLabels(),
            ),
          ),
        ),
      );
      final sky = tester.widget<Image>(
        find.byKey(const Key('world-stage-sky')),
      );
      final base = tester.widget<Image>(
        find.byKey(const Key('world-stage-cleanplate')),
      );
      final light = tester.widget<Image>(
        find.byKey(const Key('world-stage-light')),
      );
      expect(
        (sky.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l0_behind/sky_day_full.webp',
      );
      expect(
        (base.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l1_base/cleanplate_full.webp',
      );
      expect(
        (light.image as AssetImage).assetName,
        'game_assets/runtime/scenes/S05_stadtstrasse_01/l4_fx_light/sunbeams_morning_full.webp',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('rain state selects the rain sky and scene-specific overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: Stack(
            fit: StackFit.expand,
            children: [
              WorldSceneStages(
                registry: _cityRegistry(
                  sceneId: 'S05_stadtstrasse_01',
                  skySceneId: 'S05_stadtstrasse_01',
                  lightFile: 'sunbeams_morning_full.webp',
                ),
                scene: SceneId.s05Stadtstrasse01,
                hourOfDay: 8,
                isRaining: true,
                labels: _sceneLabels(),
              ),
              WorldSceneForeground(
                registry: _cityRegistry(
                  sceneId: 'S05_stadtstrasse_01',
                  skySceneId: 'S05_stadtstrasse_01',
                  lightFile: 'sunbeams_morning_full.webp',
                ),
                scene: SceneId.s05Stadtstrasse01,
                isRaining: true,
              ),
            ],
          ),
        ),
      ),
    );
    final sky = tester.widget<Image>(find.byKey(const Key('world-stage-sky')));
    final rain = tester.widget<Image>(
      find.byKey(const Key('world-stage-rain-overlay')),
    );
    expect(
      (sky.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S05_stadtstrasse_01/l0_behind/sky_rain_full.webp',
    );
    expect(
      (rain.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S05_stadtstrasse_01/l4_fx_light/rain_overlay_full.webp',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('weather changes fade between dry and rainy city layers', (
    tester,
  ) async {
    var isRaining = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WorldSceneStages(
                      registry: _cityRegistry(
                        sceneId: 'S05_stadtstrasse_01',
                        skySceneId: 'S05_stadtstrasse_01',
                        lightFile: 'sunbeams_morning_full.webp',
                      ),
                      scene: SceneId.s05Stadtstrasse01,
                      hourOfDay: 8,
                      isRaining: isRaining,
                      labels: _sceneLabels(),
                    ),
                    WorldSceneForeground(
                      registry: _cityRegistry(
                        sceneId: 'S05_stadtstrasse_01',
                        skySceneId: 'S05_stadtstrasse_01',
                        lightFile: 'sunbeams_morning_full.webp',
                      ),
                      scene: SceneId.s05Stadtstrasse01,
                      isRaining: isRaining,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => setState(() => isRaining = !isRaining),
                child: const Text('Toggle rain'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Toggle rain'));
    await tester.pump();
    expect(find.byType(AnimatedSwitcher), findsNWidgets(2));

    await tester.pump(const Duration(milliseconds: 1000));
    final sky = tester.widget<Image>(find.byKey(const Key('world-stage-sky')));
    final rain = tester.widget<Image>(
      find.byKey(const Key('world-stage-rain-overlay')),
    );
    expect(
      (sky.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S05_stadtstrasse_01/l0_behind/sky_rain_full.webp',
    );
    expect(
      (rain.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S05_stadtstrasse_01/l4_fx_light/rain_overlay_full.webp',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shopping-street rain FX is the topmost L3 foreground layer', (
    tester,
  ) async {
    final baseRegistry = _cityRegistry(
      sceneId: 'S06_stadtstrasse_02',
      skySceneId: 'S06_stadtstrasse_02',
      lightFile: 'sunbeams_morning_full.webp',
    );
    final registry = AssetRegistry(
      schemaVersion: 3,
      entries: [
        ...baseRegistry.entries,
        for (var frame = 1; frame <= 3; frame++)
          AssetManifestEntry(
            id: 'foreground_$frame',
            file:
                'game_assets/runtime/scenes/S06_stadtstrasse_02/l3_occlusion/urban_foreground_${frame.toString().padLeft(2, '0')}_trans.webp',
            status: 'approved',
            role: 'scene',
            sha256: 'foreground',
          ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneForeground(
            registry: registry,
            scene: SceneId.s06Stadtstrasse02,
            isRaining: true,
          ),
        ),
      ),
    );

    final foreground = tester.widget<Stack>(
      find.byKey(const Key('world-scene-l3-foreground')),
    );
    expect(foreground.children, hasLength(4));
    expect(foreground.children.last, isA<AnimatedSwitcher>());
    final rain = tester.widget<Image>(
      find.byKey(const Key('world-stage-rain-overlay')),
    );
    expect(
      (rain.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S06_stadtstrasse_02/l4_fx_light/rain_street_fx_full.webp',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('city park reuses the approved shopping-street sky assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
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
            labels: _sceneLabels(),
          ),
        ),
      ),
    );
    final sky = tester.widget<Image>(find.byKey(const Key('world-stage-sky')));
    final light = tester.widget<Image>(
      find.byKey(const Key('world-stage-light')),
    );
    expect(
      (sky.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S06_stadtstrasse_02/l0_behind/sky_evening_full.webp',
    );
    expect(
      (light.image as AssetImage).assetName,
      'game_assets/runtime/scenes/S08_stadtpark/l4_fx_light/park_lamps_dusk_night_full.webp',
    );
    expect(tester.takeException(), isNull);
  });
}
