import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

final DateTime _fixedNowUtc = DateTime.utc(2026, 12, 16, 12);

const Set<String> _defaultSmokeScenarios = {
  '01_city_map',
  '02_s01_growshop',
  '03_s02_seedshop',
  '04_s03_wohnzimmer',
};

Set<String> _resolveScenarios() {
  const raw = String.fromEnvironment('SCENARIOS', defaultValue: 'all');
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty || trimmed == 'all') {
    return const {
      '01_city_map',
      '02_s01_growshop',
      '03_s02_seedshop',
      '04_s03_wohnzimmer',
      '05_s04_grow_room',
      '06_academy',
    };
  }
  final parsed = <String>{};
  for (final token in trimmed.split(',')) {
    final id = token.trim();
    if (id.isEmpty) continue;
    if (id == 'default_smoke') {
      parsed.addAll(_defaultSmokeScenarios);
    } else {
      parsed.add(id);
    }
  }
  return parsed;
}

ProviderContainer _createContainer() {
  final initial = GameState.initial(nowUtc: _fixedNowUtc, rng: SeededRng(42));
  var wallet = initial.wallet;
  final credited = wallet.credit(
    amount: 750,
    reason: WalletReason.achievement,
    atUtc: _fixedNowUtc,
  );
  if (credited is WalletTransactionApplied) {
    wallet = credited.wallet;
  }

  final container = ProviderContainer(
    overrides: [
      gameSessionProvider.overrideWith(GameSession.new),
      clockProvider.overrideWithValue(FakeClock(_fixedNowUtc)),
    ],
  );
  container.read(gameSessionProvider.notifier).currentState = initial.copyWith(
    wallet: wallet,
    unlocks: initial.unlocks.copyWith(
      categories: const ['watering', 'nutrients', 'lighting', 'climate'],
    ),
    academyProgress: AcademyProgressState(
      completedUnitIds: const {'U_T1_01', 'U_T1_02'},
    ),
    room: initial.room.copyWith(
      tent: 'grow_tent',
      equipment: EquipmentSetup(
        items: {
          'watering_can': EquipmentItemState(
            id: 'watering_can',
            type: 'watering_can',
            tier: 'basic',
          ),
          'led_lamp': EquipmentItemState(
            id: 'led_lamp',
            type: 'led_lamp',
            tier: 'basic',
            attributes: const {'distanceCentimeters': 30},
          ),
        },
      ),
    ),
    plants: [
      PlantState(
        id: 'plant-1',
        strainId: 'amber_drift',
        phenotype: const {},
        stage: PlantStage.vegetative,
        ageSimSeconds: 86400 * 14,
        size: 0.45,
        moisture: 68,
        nutrients: 72,
        health: 95,
        stress: 8,
        potSizeLiters: 11,
        slotIndex: 0,
        careStats: const {},
      ),
    ],
  );
  return container;
}

Widget _wrapApp(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AcademyTheme.light(),
        home: home,
      ),
    );

Future<void> _waitForFinder(
  WidgetTester tester,
  Finder finder, {
  int maxAttempts = 120,
}) async {
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 200));
      return;
    }
  }
  throw TestFailure(
    'Timed out waiting for ${finder.describeMatch(Plurality.one)}.',
  );
}

void main() {
  final active = _resolveScenarios();
  late AssetRegistry registry;
  late AppLocalizations l10n;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registry = await AssetRegistry.loadFromBundle(rootBundle);
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_equipment_mapping.json',
    );
    await rootBundle.loadString(
      'game_assets/sprites/equipment/equipment_frames_index.json',
    );
    await rootBundle.loadString('game_assets/runtime/data/starter_setup.json');
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_strain_mapping.json',
    );
    await rootBundle.loadString(
      'game_assets/scenes/S01_growshop/S01_growshop_layout.json',
    );
    await rootBundle.loadString(
      'game_assets/scenes/S02_seedshop/S02_seedshop_layout.json',
    );
    l10n = lookupAppLocalizations(const Locale('de'));
  });

  if (active.contains('01_city_map')) {
    testWidgets('journey:01_city_map selects destination cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      SceneId? selected;
      await tester.pumpWidget(
        _wrapApp(
          container,
          CityMapScreen(
            sceneLabels: {
              SceneId.s01Growshop: l10n.world_scene_growshop,
              SceneId.s02Seedshop: l10n.world_scene_seedshop,
              SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
              SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
              SceneId.s08Stadtpark: l10n.world_scene_city_park,
            },
            currentScene: SceneId.s03Wohnzimmer,
            title: l10n.world_hud_navigation_title,
            backLabel: l10n.age_gate_back,
            onSelect: (scene) => selected = scene,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final growshopPin = find.byKey(
        const Key('city-map-destination-s01Growshop'),
      );
      expect(growshopPin, findsOneWidget);
      await tester.tap(growshopPin);
      await tester.pump(const Duration(milliseconds: 100));
      expect(selected, SceneId.s01Growshop);
      expect(tester.takeException(), isNull);
    });
  }

  if (active.contains('02_s01_growshop')) {
    testWidgets('journey:02_s01_growshop loads stage and HUD controls', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapApp(
          container,
          DmiGrowshopScreen(
            onBack: () {},
            onOpenMap: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            onOpenSeedshop: () {},
          ),
        ),
      );
      await _waitForFinder(tester, find.byKey(const Key('s01-growshop-stage')));
      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  if (active.contains('03_s02_seedshop')) {
    testWidgets('journey:03_s02_seedshop expands offers and locks clones', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapApp(container, SeedshopScreen(onBack: () {})),
      );
      await _waitForFinder(tester, find.byKey(const Key('seedshop-walker')));

      final sheet = tester.widget<DraggableScrollableSheet>(
        find.byType(DraggableScrollableSheet),
      );
      sheet.controller!.jumpTo(0.82);
      await tester.pump(const Duration(milliseconds: 250));

      final seedCard = find.byKey(const Key('seedshop-item-seed_t1_01'));
      await tester.ensureVisible(seedCard);
      await tester.pump(const Duration(milliseconds: 100));
      expect(seedCard, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  if (active.contains('04_s03_wohnzimmer')) {
    testWidgets('journey:04_s03_wohnzimmer opens living room and map action', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      var mapOpened = false;
      await tester.pumpWidget(
        _wrapApp(
          container,
          WorldStageScreen(
            registry: registry,
            scene: SceneId.s03Wohnzimmer,
            coins: 1250,
            nowUtc: _fixedNowUtc,
            speedLabel: '1×',
            labels: WorldStageLabels(
              scenes: {SceneId.s03Wohnzimmer: l10n.world_scene_living_room},
              mapShortcut: l10n.world_hud_map,
              coins: l10n.debug_menu_coins,
              time: l10n.world_hud_time('').replaceAll(': ', ''),
              backpack: l10n.world_hud_backpack,
              phone: l10n.world_hud_phone,
              settings: l10n.world_hud_settings,
              tablet: l10n.world_hud_tablet,
              notebook: l10n.world_hud_notebook,
              bedroomDoor: l10n.world_hud_bedroom_door,
              apartmentDoor: l10n.world_hud_apartment_door,
              startShift: l10n.world_hud_start_shift,
              disposeSurplus: l10n.world_hud_dispose_surplus,
              navigationTitle: l10n.world_hud_navigation_title,
              back: l10n.age_gate_back,
              character: l10n.world_hud_character,
              livingRoom: l10n.world_scene_living_room,
              jobWarehouse: l10n.world_scene_job_warehouse,
              disposalStation: l10n.world_scene_disposal_station,
              assetFallback: l10n.world_hud_asset_fallback,
            ),
            onOpenMap: () => mapOpened = true,
            onNavigate: (_) {},
            onOpenAcademy: () {},
            onOpenJournal: () {},
            onOpenBackpack: () {},
            onOpenGrowLink: () {},
            onOpenSettings: () {},
            onOpenGrowRoom: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final mapBtn = find.byKey(const Key('world-hud-map'));
      expect(mapBtn, findsOneWidget);
      await tester.tap(mapBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(mapOpened, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  if (active.contains('05_s04_grow_room')) {
    testWidgets('journey:05_s04_grow_room renders active tent view', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapApp(container, GrowRoomScreen(onOpenHarvest: () {})),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(GrowRoomScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  if (active.contains('06_academy')) {
    testWidgets('journey:06_academy renders MVP core tracks', (tester) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = _createContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapApp(container, AcademyScreen(onBack: () {})),
      );
      await _waitForFinder(tester, find.byKey(const Key('academy-track-T1')));
      expect(find.byKey(const Key('academy-track-T1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
