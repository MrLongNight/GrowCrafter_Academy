import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/collapsible_game_hud_bar.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const viewports = <Size>[
    Size(960, 540),
    Size(1000, 450),
  ];

  for (final viewport in viewports) {
    testWidgets('world stage fits ${viewport.width}x${viewport.height}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: WorldStageScreen(
            registry: AssetRegistry.empty,
            scene: SceneId.s03Wohnzimmer,
            coins: 125,
            nowUtc: DateTime.utc(2027, 1, 1, 12),
            speedLabel: '1x',
            labels: const WorldStageLabels(
              scenes: {SceneId.s03Wohnzimmer: 'Wohnzimmer'},
              mapShortcut: 'Karte',
              coins: 'Münzen',
              time: 'Zeit',
              backpack: 'Rucksack',
              phone: 'Telefon',
              settings: 'Einstellungen',
              tablet: 'Akademie',
              notebook: 'Notizbuch',
              bedroomDoor: 'Schlafzimmer',
              apartmentDoor: 'Ausgang',
              startShift: 'Schicht starten',
              disposeSurplus: 'Entsorgen',
              navigationTitle: 'Navigation',
              back: 'Zurück',
              character: 'Spieler',
              livingRoom: 'Wohnzimmer',
              jobWarehouse: 'Lager',
              disposalStation: 'Entsorgung',
              assetFallback: 'Szene nicht verfügbar',
            ),
            onNavigate: (_) {},
            onOpenAcademy: () {},
            onOpenBackpack: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            showFirstGrowChecklist: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('world-hud-coins')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('world stage remains usable at 1.3x text scale', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 450);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child!,
        ),
        home: WorldStageScreen(
            registry: AssetRegistry.empty,
            scene: SceneId.s03Wohnzimmer,
            coins: 125,
            nowUtc: DateTime.utc(2027, 1, 1, 12),
            speedLabel: '1x',
            labels: const WorldStageLabels(
              scenes: {SceneId.s03Wohnzimmer: 'Wohnzimmer'},
              mapShortcut: 'Karte',
              coins: 'Münzen',
              time: 'Zeit',
              backpack: 'Rucksack',
              phone: 'Telefon',
              settings: 'Einstellungen',
              tablet: 'Akademie',
              notebook: 'Notizbuch',
              bedroomDoor: 'Schlafzimmer',
              apartmentDoor: 'Ausgang',
              startShift: 'Schicht starten',
              disposeSurplus: 'Entsorgen',
              navigationTitle: 'Navigation',
              back: 'Zurück',
              character: 'Spieler',
              livingRoom: 'Wohnzimmer',
              jobWarehouse: 'Lager',
              disposalStation: 'Entsorgung',
              assetFallback: 'Szene nicht verfügbar',
            ),
            onNavigate: (_) {},
            onOpenAcademy: () {},
            onOpenBackpack: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            showFirstGrowChecklist: false,
          ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('world-hud-map')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsible HUD controls remain reachable in narrow layouts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 240);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: CollapsibleGameHudBar(
                isTop: true,
                expandedChild: const Text('Expanded status content'),
                collapsedChild: const Icon(Icons.info_outline),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final toggle = find.byKey(const Key('game-hud-top-toggle'));
    expect(toggle, findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
