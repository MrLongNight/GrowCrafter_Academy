import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

AssetRegistry _registry(List<AssetManifestEntry> entries) =>
    AssetRegistry(schemaVersion: 3, entries: entries);

String _frameFile(String prefix, int frame) =>
    '$prefix${frame.toString().padLeft(2, '0')}.webp';

AssetManifestEntry _entry(
  String scene,
  String layer,
  String file, {
  double? fps,
  int? frames,
}) => AssetManifestEntry(
  id: '${scene}_${layer}_$file',
  file: 'game_assets/runtime/scenes/$scene/$layer/$file',
  status: 'approved',
  role: 'scene',
  sha256: 'test',
  layer: layer,
  fps: fps,
  frames: frames,
);

const _labels = WorldSceneLabels(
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
  testWidgets('S05 renders an approved L2 parked prop and pedestrian loop', (
    tester,
  ) async {
    final registry = _registry([
      _entry('S05_stadtstrasse_01', 'l1_base', 'cleanplate_full.webp'),
      _entry('S05_stadtstrasse_01', 'l2_dynamic', 'parked_cars_01_trans.webp'),
      for (var frame = 1; frame <= 4; frame++) ...[
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('vehicle_kombi_blue_trans_f', frame),
          fps: 8,
          frames: 4,
        ),
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('vehicle_bike_commuter_trans_f', frame),
          fps: 7,
          frames: 4,
        ),
      ],
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          'pedestrian_jogger_trans_f${frame.toString().padLeft(2, '0')}.webp',
          fps: 8,
          frames: 6,
        ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('pedestrian_stroller_trans_f', frame),
          fps: 6,
          frames: 6,
        ),
      for (var frame = 1; frame <= 4; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('pigeon_bird_loops_trans_g01_f', frame),
          fps: 6,
          frames: 4,
        ),
      for (var frame = 1; frame <= 4; frame++) ...[
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('pigeon_bird_loops_trans_g02_f', frame),
          fps: 6,
          frames: 4,
        ),
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          _frameFile('comedy_bin_dog_loops_trans_g01_f', frame),
          fps: 7,
          frames: 4,
        ),
      ],
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneStages(
            registry: registry,
            scene: SceneId.s05Stadtstrasse01,
            hourOfDay: 12,
            labels: _labels,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('world-stage-l2-parked-car')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-vehicle-kombi')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-vehicle-bike')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('world-stage-l2-pedestrian')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-pedestrian-stroller')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('world-stage-l2-pigeon')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-pigeon-group-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-comedy-bin-dog')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S05 exposes its approved L3 depth objects as a foreground', (
    tester,
  ) async {
    final registry = _registry([
      for (var frame = 1; frame <= 3; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l3_occlusion',
          'street_foreground_${frame.toString().padLeft(2, '0')}_trans.webp',
        ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneForeground(
            registry: registry,
            scene: SceneId.s05Stadtstrasse01,
          ),
        ),
      ),
    );

    for (var frame = 1; frame <= 3; frame++) {
      expect(
        find.byKey(Key('world-stage-l3-street-foreground-$frame')),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('S06 composes the cafe props, shopper loop and L3 street edge', (
    tester,
  ) async {
    final registry = _registry([
      _entry('S06_stadtstrasse_02', 'l1_base', 'cleanplate_full.webp'),
      _entry(
        'S06_stadtstrasse_02',
        'l2_dynamic',
        'cafe_street_furniture_01_trans.webp',
      ),
      for (var frame = 1; frame <= 4; frame++) ...[
        _entry(
          'S06_stadtstrasse_02',
          'l2_dynamic',
          _frameFile('vehicle_citybus_trans_f', frame),
          fps: 8,
          frames: 4,
        ),
        _entry(
          'S06_stadtstrasse_02',
          'l2_dynamic',
          _frameFile('vehicle_bikecourier_trans_f', frame),
          fps: 8,
          frames: 4,
        ),
      ],
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S06_stadtstrasse_02',
          'l2_dynamic',
          'pedestrian_shopper_trans_f${frame.toString().padLeft(2, '0')}.webp',
          fps: 8,
          frames: 6,
        ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S06_stadtstrasse_02',
          'l2_dynamic',
          _frameFile('pedestrian_business_trans_f', frame),
          frames: 6,
        ),
      for (var frame = 1; frame <= 3; frame++)
        _entry(
          'S06_stadtstrasse_02',
          'l3_occlusion',
          'urban_foreground_${frame.toString().padLeft(2, '0')}_trans.webp',
        ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: Column(
            children: [
              Expanded(
                child: WorldSceneStages(
                  registry: registry,
                  scene: SceneId.s06Stadtstrasse02,
                  hourOfDay: 14,
                  labels: _labels,
                ),
              ),
              Expanded(
                child: WorldSceneForeground(
                  registry: registry,
                  scene: SceneId.s06Stadtstrasse02,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.byKey(const Key('world-stage-l2-cafe-furniture')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('world-stage-l2-vehicle-bus')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-vehicle-courier')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('world-stage-l2-pedestrian')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-pedestrian-business')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l3-urban-foreground-3')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S08 composes L2 and L3 layers', (tester) async {
    final registry = _registry([
      _entry('S08_stadtpark', 'l1_base', 'cleanplate_full.webp'),
      _entry(
        'S08_stadtpark',
        'l2_dynamic',
        'hangout_structures_xl_01_trans.webp',
      ),
      _entry(
        'S08_stadtpark',
        'l2_dynamic',
        'hangout_furniture_m_01_trans.webp',
      ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('patrol_officer_walk_trans_f', frame),
          fps: 8,
          frames: 6,
        ),
      for (var frame = 1; frame <= 4; frame++)
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('buddy_alex_idle_handover_trans_g01_f', frame),
          fps: 6,
          frames: 4,
        ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('witness_dogwalker_park_trans_f', frame),
          frames: 6,
        ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('witness_birdwatcher_trans_f', frame),
          frames: 6,
        ),
      for (var frame = 1; frame <= 4; frame++) ...[
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('park_ambient_leaves_moths_trans_g01_f', frame),
          fps: 6,
          frames: 4,
        ),
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('park_ambient_leaves_moths_trans_g02_f', frame),
          fps: 6,
          frames: 4,
        ),
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('park_ambient_loops_trans_g01_f', frame),
          fps: 6,
          frames: 4,
        ),
        _entry(
          'S08_stadtpark',
          'l2_dynamic',
          _frameFile('park_ambient_loops_trans_g02_f', frame),
          fps: 6,
          frames: 4,
        ),
      ],
      for (var frame = 1; frame <= 3; frame++)
        _entry(
          'S08_stadtpark',
          'l3_occlusion',
          _frameFile(
            'park_cover_foreground_',
            frame,
          ).replaceFirst('.webp', '_trans.webp'),
        ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: Column(
            children: [
              Expanded(
                child: WorldSceneStages(
                  registry: registry,
                  scene: SceneId.s08Stadtpark,
                  hourOfDay: 20,
                  labels: _labels,
                ),
              ),
              Expanded(
                child: WorldSceneForeground(
                  registry: registry,
                  scene: SceneId.s08Stadtpark,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.byKey(const Key('world-stage-l2-hangout-structure')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-hangout-furniture')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('world-stage-l2-patrol')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('world-stage-l2-patrol'))).width,
      lessThan(130),
    );
    expect(
      tester.getSize(find.byKey(const Key('world-stage-l2-patrol'))).height,
      lessThan(100),
    );
    expect(
      tester
          .getSize(
            find.byKey(const Key('world-stage-l2-park-leaves-moths-1')),
          )
          .width,
      lessThan(100),
    );
    expect(find.byKey(const Key('world-stage-l2-buddy-alex')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-l2-witness-dogwalker')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-witness-birdwatcher')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-park-leaves-moths-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-park-leaves-moths-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-park-ambient-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l2-park-ambient-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('world-stage-l3-park-cover-foreground-2')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S05 vehicle travels across the street while its frames loop', (
    tester,
  ) async {
    final registry = _registry([
      _entry('S05_stadtstrasse_01', 'l1_base', 'cleanplate_full.webp'),
      for (var frame = 1; frame <= 4; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          'vehicle_kombi_blue_trans_f${frame.toString().padLeft(2, '0')}.webp',
          fps: 8,
          frames: 4,
        ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneStages(
            registry: registry,
            scene: SceneId.s05Stadtstrasse01,
            hourOfDay: 12,
            labels: _labels,
          ),
        ),
      ),
    );

    final travelFinder = find.byKey(const Key('world-stage-l2-vehicle-travel'));
    expect(travelFinder, findsOneWidget);
    final startTransform = tester.widget<Transform>(travelFinder).transform;
    final startX = startTransform.getTranslation().x;
    await tester.pump(const Duration(seconds: 2));
    final movedTransform = tester.widget<Transform>(travelFinder).transform;
    final movedX = movedTransform.getTranslation().x;

    expect(movedX, greaterThan(startX));
    expect(tester.takeException(), isNull);
  });

  testWidgets('WalkerCharacter paints L3 foreground after the player', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WalkerCharacter(
            characterSprite: SizedBox(key: Key('test-player-sprite')),
            foreground: ColoredBox(
              key: Key('test-world-foreground'),
              color: Colors.transparent,
            ),
            child: SizedBox.expand(),
          ),
        ),
      ),
    );

    final stack = tester.widget<Stack>(
      find.byKey(const Key('walker-character-stack')),
    );
    final playerIndex = stack.children.indexWhere(
      (child) => child.key == const Key('walker-character-layer'),
    );
    final foregroundIndex = stack.children.indexWhere(
      (child) => child.key == const Key('walker-foreground-layer'),
    );

    expect(playerIndex, greaterThanOrEqualTo(0));
    expect(foregroundIndex, greaterThan(playerIndex));
    expect(tester.takeException(), isNull);
  });
}
