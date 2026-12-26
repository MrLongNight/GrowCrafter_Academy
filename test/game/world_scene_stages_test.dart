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
    await tester.pump();

    expect(disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S10 stays locked while indexed artwork awaits approval', (
    tester,
  ) async {
    final registry = (await tester.runAsync(
      () => AssetRegistry.loadFromBundle(),
    ))!;
    expect(registry.pendingEntriesForScene('S10_entsorgung'), hasLength(133));

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldStageScreen(
            registry: registry,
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
            canDisposeSurplus: false,
            onDisposeSurplus: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('world-stage-unavailable')), findsOneWidget);
    expect(find.byKey(const Key('world-stage-cleanplate')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('walker-hotspot-dispose-surplus')),
      findsNothing,
    );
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

  testWidgets('locked and missing scenes never render a fake background', (
    tester,
  ) async {
    const labels = WorldSceneLabels(
      livingRoom: 'Home',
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

    for (final scene in [
      SceneId.s07Balkon,
      SceneId.s09JobLager,
      SceneId.s10Entsorgung,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 960,
            height: 540,
            child: WorldSceneStages(
              registry: AssetRegistry.empty,
              scene: scene,
              hourOfDay: 12,
              labels: labels,
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('world-stage-unavailable')), findsOneWidget);
      expect(
        find.byKey(Key('world-stage-artwork-pending-${scene.folderName}')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 960,
          height: 540,
          child: WorldSceneStages(
            registry: AssetRegistry.empty,
            scene: SceneId.s08Stadtpark,
            hourOfDay: 12,
            labels: labels,
            sceneStatuses: const {
              SceneId.s08Stadtpark: SceneRuntimeStatus.assetsMissing,
            },
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('world-stage-unavailable')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-artwork-pending-S08_stadtpark')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
