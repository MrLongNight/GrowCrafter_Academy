import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

const _labels = WorldSceneLabels(
  livingRoom: 'Living room',
  jobWarehouse: 'Warehouse',
  disposalStation: 'Disposal',
  assetFallback: 'Artwork pending',
  tablet: 'Tablet',
  notebook: 'Notebook',
  bedroomDoor: 'Bedroom',
  apartmentDoor: 'Street',
  startShift: 'Start shift',
  disposeSurplus: 'Dispose surplus',
);

Widget _stage(SceneId scene, int hour) => MaterialApp(
  home: SizedBox(
    width: 960,
    height: 540,
    child: WorldSceneStages(
      registry: AssetRegistry.empty,
      scene: scene,
      hourOfDay: hour,
      labels: _labels,
    ),
  ),
);

void main() {
  testWidgets('entry quips appear only for S01, S02 and S08', (tester) async {
    const expected = {
      SceneId.s01Growshop: 'Schon wieder hier? Der Feierabend kann warten.',
      SceneId.s02Seedshop:
          'Die Pflanzen sehen heute verdächtig zufrieden aus.',
      SceneId.s08Stadtpark:
          'Frische Luft. Fast so gut wie ein guter Grow-Plan.',
    };

    for (final entry in expected.entries) {
      await tester.pumpWidget(_stage(entry.key, 12));
      expect(find.text(entry.value), findsOneWidget);
      expect(find.byKey(const Key('world-scene-entry-bubble')), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    }

    await tester.pumpWidget(_stage(SceneId.s03Wohnzimmer, 12));
    expect(find.byKey(const Key('world-scene-entry-bubble')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('living room tint changes with daylight and night', (
    tester,
  ) async {
    await tester.pumpWidget(_stage(SceneId.s03Wohnzimmer, 12));
    final day = tester.widget<ColoredBox>(
      find.byKey(const Key('world-stage-mood-tint')),
    );
    expect(day.color, const Color(0x12F6D6A4));

    await tester.pumpWidget(_stage(SceneId.s03Wohnzimmer, 22));
    final night = tester.widget<ColoredBox>(
      find.byKey(const Key('world-stage-mood-tint')),
    );
    expect(night.color, const Color(0x243D5480));
    expect(tester.takeException(), isNull);
  });

  testWidgets('grow tent keeps a warm light tint after dark', (tester) async {
    await tester.pumpWidget(_stage(SceneId.s04SchlafzimmerGrowzelt, 22));
    final tint = tester.widget<ColoredBox>(
      find.byKey(const Key('world-stage-mood-tint')),
    );
    expect(tint.color, const Color(0x25E7A94F));
    expect(tester.takeException(), isNull);
  });
}
