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
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:growcrafter_academy/ui/character/character_designer_screen.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/game/scene_transition_screen.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'screenshot_harness.dart';

final DateTime _fixedNowUtc = DateTime.utc(2026, 12, 16, 12);

/// Deterministic, populated game state so HUDs, plants, shops and Academy
/// render representative content for visual inspection and future Golden diffs.
GameState _buildRepresentativeState() {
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

  final plant = PlantState(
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
  );

  return initial.copyWith(
    wallet: wallet,
    unlocks: initial.unlocks.copyWith(
      categories: const ['watering', 'nutrients', 'lighting', 'climate'],
    ),
    academyProgress: AcademyProgressState(
      completedUnitIds: const {'U_T1_01', 'U_T1_02'},
    ),
    room: initial.room.copyWith(
      tent: 'tent_t1_01',
      equipment: EquipmentSetup(
        items: {
          'watering_can': EquipmentItemState(
            id: 'watering_can',
            type: 'watering_can',
            tier: 'basic',
          ),
          'lamp': EquipmentItemState(
            id: 'lamp',
            type: 'led_lamp',
            tier: 'tier_1',
            attributes: const {
              'sourceProductId': 'led_t1_01',
              'distanceCentimeters': 30,
            },
          ),
          'exhaust': EquipmentItemState(
            id: 'exhaust',
            type: 'exhaust_fan',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'vent_t1_01', 'speed': 0.8},
          ),
          'carbon_filter': EquipmentItemState(
            id: 'carbon_filter',
            type: 'carbon_filter',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'vent_t1_01'},
          ),
          'circulation': EquipmentItemState(
            id: 'circulation',
            type: 'circulation_fan',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'vent_t1_01'},
          ),
          'measurement': EquipmentItemState(
            id: 'measurement',
            type: 'thermo_hygrometer',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'met_t1_01'},
          ),
          'timer': EquipmentItemState(
            id: 'timer',
            type: 'timer',
            tier: 'tier_1',
            attributes: const {
              'sourceProductId': 'led_acc_t1_01',
              'onHour': 6,
              'offHour': 0,
            },
          ),
          'security': EquipmentItemState(
            id: 'security',
            type: 'security_lock',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'sec_t1_01'},
          ),
          'pot_1': EquipmentItemState(
            id: 'pot_1',
            type: 'fabric_pot',
            tier: 'tier_1',
            attributes: const {'sourceProductId': 'soil_t1_01'},
          ),
        },
      ),
    ),
    plants: [plant],
  );
}

ProviderContainer _createSessionContainer() {
  final container = ProviderContainer(
    overrides: [
      gameSessionProvider.overrideWith(GameSession.new),
      clockProvider.overrideWithValue(FakeClock(_fixedNowUtc)),
    ],
  );
  container.read(gameSessionProvider.notifier).currentState =
      _buildRepresentativeState();
  return container;
}

WorldStageLabels _worldLabels(AppLocalizations l10n) => WorldStageLabels(
  scenes: {
    SceneId.s01Growshop: l10n.world_scene_growshop,
    SceneId.s02Seedshop: l10n.world_scene_seedshop,
    SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
    SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
    SceneId.s05Stadtstrasse01: l10n.world_scene_residential_street,
    SceneId.s06Stadtstrasse02: l10n.world_scene_shopping_street,
    SceneId.s08Stadtpark: l10n.world_scene_city_park,
    SceneId.s09JobLager: l10n.world_scene_job_warehouse,
    SceneId.s10Entsorgung: l10n.world_scene_disposal_station,
  },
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
  weather: l10n.world_hud_weather,
);

Future<void> _waitForFinder(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 50));
    if (stopwatch.elapsed >= timeout) {
      break;
    }
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 200));
      final loadingIndicators = find.byType(CircularProgressIndicator);
      if (loadingIndicators.evaluate().isNotEmpty) {
        throw TestFailure(
          'Screenshot readiness check failed: '
          '${loadingIndicators.evaluate().length} CircularProgressIndicator '
          'widget(s) remain visible after settling '
          '${finder.describeMatch(Plurality.one)}.',
        );
      }
      stopwatch.stop();
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
  }
  stopwatch.stop();
  throw TestFailure(
    'Timed out after ${stopwatch.elapsed.inMilliseconds} ms waiting for '
    '${finder.describeMatch(Plurality.one)}; refusing to capture an incomplete '
    'screenshot.',
  );
}

final class _ScreenSpec {
  const _ScreenSpec({
    required this.id,
    required this.buildScreen,
    this.settle,
    this.initialPump = const Duration(milliseconds: 250),
  });

  final String id;
  final Widget Function(AssetRegistry registry, AppLocalizations l10n)
  buildScreen;
  final Future<void> Function(WidgetTester tester)? settle;
  final Duration initialPump;
}

void main() {
  final mode = ScreenshotMode.fromEnvironment();
  final viewports = ViewportProfile.resolveFromEnvironment();
  final requestedScreens = resolveRequestedScreens();
  final records = <CapturedScreenshotRecord>[];
  late AssetRegistry registry;
  late AppLocalizations l10nDe;

  final specs = <_ScreenSpec>[
    _ScreenSpec(
      id: 'city_map',
      buildScreen: (_, l10n) => CityMapScreen(
        sceneLabels: {
          SceneId.s01Growshop: l10n.world_scene_growshop,
          SceneId.s02Seedshop: l10n.world_scene_seedshop,
          SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
          SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
          SceneId.s07Balkon: l10n.world_scene_balcony,
          SceneId.s08Stadtpark: l10n.world_scene_city_park,
          SceneId.s09JobLager: l10n.world_scene_job_warehouse,
          SceneId.s10Entsorgung: l10n.world_scene_disposal_station,
        },
        disabledReasons: {
          SceneId.s07Balkon: l10n.city_map_scene_assets_pending,
          SceneId.s09JobLager: l10n.city_map_scene_assets_pending,
          SceneId.s10Entsorgung: l10n.city_map_disposal_locked_reason,
        },
        currentScene: SceneId.s03Wohnzimmer,
        title: l10n.world_hud_navigation_title,
        backLabel: l10n.age_gate_back,
        academyLabel: l10n.academy_ui_academy_mvp_core,
        onOpenAcademy: () {},
        journalLabel: l10n.world_hud_notebook,
        onOpenJournal: () {},
        inventoryLabel: l10n.world_hud_backpack,
        onOpenInventory: () {},
        growLinkLabel: l10n.world_hud_phone,
        onOpenGrowLink: () {},
        workLabel: l10n.world_hud_start_shift,
        onOpenWork: () {},
        settingsLabel: l10n.world_hud_settings,
        onOpenSettings: () {},
        characterLabel: l10n.world_hud_character,
        onOpenCharacterDesigner: () {},
        onSelect: (_) {},
      ),
    ),
    // WORLD-05: Capture S01 independently before correcting its authored asset placement.
    _ScreenSpec(
      id: 's01_growshop',
      buildScreen: (_, _) => DmiGrowshopScreen(
        animateScene: false,
        variationSeed: 42,
        onBack: () {},
        onOpenMap: () {},
        onOpenGrowLink: () {},
        onOpenSettings: () {},
        onOpenSeedshop: () {},
      ),
      settle: (tester) =>
          _waitForFinder(tester, find.byKey(const Key('s01-growshop-stage'))),
    ),
    _ScreenSpec(
      id: 's02_seedshop',
      buildScreen: (_, _) =>
          SeedshopScreen(animateScene: false, variationSeed: 42, onBack: () {}),
      settle: (tester) =>
          _waitForFinder(tester, find.byKey(const Key('seedshop-walker'))),
    ),
    _ScreenSpec(
      id: 's03_wohnzimmer',
      buildScreen: (reg, l10n) => WorldStageScreen(
        registry: reg,
        scene: SceneId.s03Wohnzimmer,
        coins: 1250,
        nowUtc: _fixedNowUtc,
        speedLabel: '1×',
        labels: _worldLabels(l10n),
        onOpenMap: () {},
        onNavigate: (_) {},
        onOpenAcademy: () {},
        onOpenJournal: () {},
        onOpenBackpack: () {},
        onOpenGrowLink: () {},
        onOpenSettings: () {},
        onOpenGrowRoom: () {},
      ),
    ),
    _ScreenSpec(
      id: 's04_grow_room',
      buildScreen: (_, _) => GrowRoomScreen(onOpenHarvest: () {}),
    ),
    _ScreenSpec(
      id: 's04_grow_room_open',
      buildScreen: (_, _) => GrowRoomScreen(onOpenHarvest: () {}),
      settle: (tester) async {
        await _waitForFinder(tester, find.byKey(const Key('tent-open')));
        await tester.tap(find.byKey(const Key('tent-open')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        await _waitForFinder(
          tester,
          find.byKey(const Key('tent-zone-floorPots')),
        );
        expect(find.byKey(const Key('tent-open')), findsNothing);
        expect(find.byKey(const Key('tent-zone-floorPots')), findsOneWidget);
      },
    ),
    _ScreenSpec(
      id: 's05_stadtstrasse_01',
      buildScreen: (reg, _) => SceneTransitionScreen(
        registry: reg,
        scene: SceneId.s05Stadtstrasse01,
        onComplete: () {},
      ),
      initialPump: const Duration(milliseconds: 1200),
    ),
    _ScreenSpec(
      id: 's06_stadtstrasse_02',
      buildScreen: (reg, _) => SceneTransitionScreen(
        registry: reg,
        scene: SceneId.s06Stadtstrasse02,
        onComplete: () {},
      ),
      initialPump: const Duration(milliseconds: 1200),
    ),
    _ScreenSpec(
      id: 's08_stadtpark',
      buildScreen: (reg, l10n) => WorldStageScreen(
        registry: reg,
        scene: SceneId.s08Stadtpark,
        coins: 1250,
        nowUtc: _fixedNowUtc,
        speedLabel: '1×',
        labels: _worldLabels(l10n),
        onOpenMap: () {},
        onNavigate: (_) {},
        onOpenAcademy: () {},
        onOpenJournal: () {},
        onOpenBackpack: () {},
        onOpenGrowLink: () {},
        onOpenSettings: () {},
        onOpenGrowRoom: () {},
      ),
    ),
    _ScreenSpec(
      id: 'academy',
      buildScreen: (_, _) => AcademyScreen(onBack: () {}),
      settle: (tester) =>
          _waitForFinder(tester, find.byKey(const Key('academy-track-T1'))),
    ),
    _ScreenSpec(
      id: 'character_designer',
      buildScreen: (_, _) => CharacterDesignerScreen(onClose: () {}),
      settle: (tester) => _waitForFinder(
        tester,
        find.byKey(const Key('wardrobe-character-stage')),
      ),
    ),
    _ScreenSpec(
      id: 'settings',
      buildScreen: (_, _) => SettingsScreen(
        selectedLocale: ValueNotifier<Locale?>(const Locale('de')),
        onLocaleChanged: (_) {},
        examsEnabled: ValueNotifier<bool>(true),
        onExamsEnabledChanged: (_) {},
        timeFactor: ValueNotifier<SpeedFactor>(SpeedFactor.x1),
        onTimeFactorChanged: (_) {},
        onDeleteSave: () async {},
        onOpenCharacterDesigner: () {},
        musicVolume: ValueNotifier<double>(0.6),
        sfxVolume: ValueNotifier<double>(0.8),
        onMusicVolumeChanged: (_) {},
        onSfxVolumeChanged: (_) {},
        remindersEnabled: ValueNotifier<bool>(false),
        onRemindersEnabledChanged: (_) {},
      ),
    ),
  ];

  final knownIds = specs.map((spec) => spec.id).toSet();
  if (requestedScreens != null) {
    final unknown = requestedScreens.difference(knownIds);
    if (unknown.isNotEmpty) {
      throw ArgumentError(
        'Unknown SCREENS value(s): ${unknown.join(', ')}. '
        'Valid IDs: ${specs.map((s) => s.id).join(', ')}',
      );
    }
  }

  final activeSpecs = requestedScreens == null
      ? specs
      : specs.where((spec) => requestedScreens.contains(spec.id)).toList();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFlutterSdkFonts();
    await Future.wait<String>([
      rootBundle.loadString('game_assets/runtime/data/growshop_catalog.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/growshop_equipment_mapping.json',
      ),
      rootBundle.loadString(
        'game_assets/sprites/equipment/equipment_frames_index.json',
      ),
      rootBundle.loadString('game_assets/runtime/data/seedshop_catalog.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/seedshop_strain_mapping.json',
      ),
      rootBundle.loadString(
        'game_assets/scenes/S01_growshop/S01_growshop_layout.json',
      ),
      rootBundle.loadString(
        'game_assets/scenes/S02_seedshop/S02_seedshop_layout.json',
      ),
      rootBundle.loadString('game_assets/runtime/data/starter_setup.json'),
    ]);
    registry = await AssetRegistry.loadFromBundle(rootBundle);
    await Future.wait([
      rootBundle.loadString('game_assets/runtime/data/growshop_catalog.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/growshop_equipment_mapping.json',
      ),
      rootBundle.loadString(
        'game_assets/sprites/equipment/equipment_frames_index.json',
      ),
      rootBundle.loadString('game_assets/runtime/data/starter_setup.json'),
      rootBundle.loadString('game_assets/runtime/data/seedshop_catalog.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/seedshop_strain_mapping.json',
      ),
      rootBundle.loadString(
        'game_assets/scenes/S01_growshop/S01_growshop_layout.json',
      ),
      rootBundle.loadString(
        'game_assets/scenes/S02_seedshop/S02_seedshop_layout.json',
      ),
      rootBundle.loadString('game_assets/runtime/data/skill_tree.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/character_wardrobe_catalog.json',
      ),
    ]);
    l10nDe = lookupAppLocalizations(const Locale('de'));
  });

  tearDownAll(() async {
    await writeScreenshotManifest(records, mode: mode);
  });

  testWidgets('screenshot readiness enforces a wall-clock timeout', (
    tester,
  ) async {
    TestFailure? caught;
    try {
      await _waitForFinder(
        tester,
        find.byKey(const Key('screenshot-readiness-never-present')),
        timeout: const Duration(milliseconds: 100),
      );
    } on TestFailure catch (error) {
      caught = error;
    }
    expect(caught, isNotNull);
    expect(caught!.message, contains('Timed out'));
  });

  for (final viewport in viewports) {
    group('viewport:${viewport.id}', () {
      for (final spec in activeSpecs) {
        testWidgets('screen:${spec.id}', (tester) async {
          final container = _createSessionContainer();
          addTearDown(container.dispose);

          final record = await captureOrVerifyScreen(
            tester,
            screenId: spec.id,
            viewport: viewport,
            mode: mode,
            container: container,
            screen: spec.buildScreen(registry, l10nDe),
            settle: spec.settle,
            initialPump: spec.initialPump,
          );
          records.add(record);
        });
      }
    });
  }
}
