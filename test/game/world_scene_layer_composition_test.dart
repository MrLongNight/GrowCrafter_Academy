import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

AssetRegistry _registry(List<AssetManifestEntry> entries) => AssetRegistry(
  schemaVersion: 3,
  entries: entries,
);

AssetManifestEntry _entry(
  String scene,
  String layer,
  String file, {
  double? fps,
  int? frames,
}) => AssetManifestEntry(
  id: '${scene}_${layer}_${file}',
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
      _entry(
        'S05_stadtstrasse_01',
        'l1_base',
        'cleanplate_full.webp',
      ),
      _entry(
        'S05_stadtstrasse_01',
        'l2_dynamic',
        'parked_cars_01_trans.webp',
      ),
      for (var frame = 1; frame <= 6; frame++)
        _entry(
          'S05_stadtstrasse_01',
          'l2_dynamic',
          'pedestrian_jogger_trans_f${frame.toString().padLeft(2, '0')}.webp',
          fps: 8,
          frames: 6,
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

    expect(find.byKey(const Key('world-stage-l2-parked-car')), findsOneWidget);
    expect(find.byKey(const Key('world-stage-l2-pedestrian')), findsOneWidget);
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

  testWidgets('WalkerCharacter paints L3 foreground after the player', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WalkerCharacter(
            child: const SizedBox.expand(),
            characterSprite: const SizedBox(
              key: Key('test-player-sprite'),
            ),
            foreground: const ColoredBox(
              key: Key('test-world-foreground'),
              color: Colors.transparent,
            ),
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
