import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart'
    as scene_layout;
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late final AssetRegistry cachedRegistry;
  late final scene_layout.SceneLayoutConfig cachedLayout;

  setUpAll(() async {
    cachedRegistry = await AssetRegistry.loadFromBundle();
    cachedLayout = await scene_layout.SceneLayoutConfig.loadFromBundle(
      scene_layout.SceneLayoutConfig.assetPath,
    );
  });

  Future<AssetRegistry> loadRegistry() async => cachedRegistry;

  test('S01 exterior traffic uses distant street perspective scale', () {
    final vehicles = cachedLayout.movingTracks.singleWhere(
      (track) => track.trackId == 'street_vehicles',
    );
    final pedestrians = cachedLayout.movingTracks.singleWhere(
      (track) => track.trackId == 'sidewalk_pedestrians',
    );

    expect(vehicles.scale, 0.62);
    expect(pedestrians.scale, 0.58);
  });

  test('S01 sprite bottom padding matches measured file prefixes', () {
    expect(s01SpriteBottomPadFraction('cat_sleep_trans_f01.webp'), 24 / 180);
    expect(
      s01SpriteBottomPadFraction('cat_wake_greet_trans_f01.webp'),
      23 / 180,
    );
    expect(s01SpriteBottomPadFraction('shelf_set_a_01_trans.webp'), 16 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_a_07_trans.webp'), 30 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_a_09_trans.webp'), 29 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_01_trans.webp'), 23 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_03_trans.webp'), 20 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_05_trans.webp'), 20 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_08_trans.webp'), 28 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_09_trans.webp'), 27 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_16_trans.webp'), 27 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_10_trans.webp'), 32 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_15_trans.webp'), 32 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_11_trans.webp'), 18 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_12_trans.webp'), 34 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_13_trans.webp'), 26 / 180);
    expect(s01SpriteBottomPadFraction('shelf_set_b_14_trans.webp'), 21 / 180);
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_idle_trans_f01.webp'),
      42 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_talk_trans_f01.webp'),
      57 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_explain_trans_f01.webp'),
      59 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('shopkeeper_upper_react_trans_f01.webp'),
      80 / 520,
    );
    expect(
      s01SpriteBottomPadFraction('door_security_trans_g02_f01.webp'),
      146 / 720,
    );
    expect(
      s01SpriteBottomPadFraction('door_security_trans_g03_f01.webp'),
      195 / 720,
    );
    expect(s01SpriteBottomPadFraction('tent_demo_01_trans.webp'), 0.0);
  });

  testWidgets('S01 composes the approved shop asset groups into the room', (
    tester,
  ) async {
    final registry = await loadRegistry();
    final entries = registry.entriesForScene('S01_growshop');

    // 296 source/animation frames plus the two approved terminal overlays.
    expect(entries, hasLength(298));
    expect(
      entries.where((entry) => entry.anchorSource == null),
      isEmpty,
      reason: 'Every S01 runtime frame must retain its source anchor.',
    );
    expect(
      registry
          .entriesForLayer('S01_growshop', 'l0_behind')
          .where((entry) => entry.file.endsWith('_full.webp'))
          .every((entry) => entry.placementAlignment == Alignment.topLeft),
      isTrue,
    );
    for (final layer in ['l2_dynamic', 'l3_occlusion']) {
      expect(
        registry
            .entriesForLayer('S01_growshop', layer)
            .every(
              (entry) => entry.placementAlignment == Alignment.bottomCenter,
            ),
        isTrue,
        reason: 'S01/$layer must use manifest bottom_center anchors.',
      );
    }
    for (final layer in ['l1_base', 'l4_fx_light']) {
      expect(
        registry
            .entriesForLayer('S01_growshop', layer)
            .every((entry) => entry.placementAlignment == Alignment.topLeft),
        isTrue,
        reason: 'S01/$layer must use manifest top_left anchors.',
      );
    }
    expect(
      entries
          .where((entry) => entry.layer == 'l3_occlusion')
          .where(
            (entry) =>
                entry.id == 'display_bezel' || entry.id == 'wall_terminal',
          ),
      hasLength(2),
      reason: 'Both approved terminal overlays belong to runtime L3.',
    );
    expect(
      entries.where((entry) => entry.anchorApplied != entry.anchorSource),
      isNotEmpty,
      reason: 'Processor anchor deviations must remain visible, not hidden.',
    );
    expect(
      entries.where((entry) => entry.file.contains('door_states_')),
      isEmpty,
      reason: 'Superseded door sheets are excluded from S01 runtime.',
    );
    expect(
      entries.where(
        (entry) => entry.file.endsWith('terminal_display_bezel_trans.webp'),
      ),
      hasLength(1),
    );
    expect(
      <String, int>{
        for (final layer in [
          'l0_behind',
          'l1_base',
          'l2_dynamic',
          'l3_occlusion',
          'l4_fx_light',
        ])
          layer: registry.entriesForLayer('S01_growshop', layer).length,
      },
      <String, int>{
        'l0_behind': 44,
        'l1_base': 1,
        'l2_dynamic': 225,
        'l3_occlusion': 14,
        'l4_fx_light': 14,
      },
    );

    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 1280,
            height: 720,
            child: GrowshopSceneStage(
              registry: registry,
              hourOfDay: 12,
              catalogueLabel: 'Katalog',
              tentsLabel: 'Growzelte',
              seedshopLabel: 'Seedshop',
              animate: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    for (final key in [
      's01-l0-vehicle-car-mint',
      's01-l0-pedestrian-coffee',
      's01-l2-tent-demo',
      's01-l2-shelf-set-a-01',
      's01-l2-shelf-set-b-16',
      's01-l2-counter-prop-01',
      's01-l2-counter-small-prop-01',
      's01-l2-wall-poster-01',
      's01-l2-floor-prop-01',
      's01-l2-shopkeeper-body',
      's01-l2-customer-hoodie',
      's01-l2-customer-tote',
      's01-l2-cat',
      's01-l2-animated-prop-dwc',
      's01-l2-mug-01',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: 'Missing $key');
    }

    expect(find.byType(Image), findsAtLeastNWidgets(60));
    for (var index = 1; index <= 9; index++) {
      expect(
        find.byKey(
          Key('s01-l2-shelf-set-a-${index.toString().padLeft(2, '0')}'),
        ),
        findsOneWidget,
      );
    }
    for (var index = 1; index <= 16; index++) {
      expect(
        find.byKey(
          Key('s01-l2-shelf-set-b-${index.toString().padLeft(2, '0')}'),
        ),
        findsOneWidget,
      );
    }
    for (var index = 1; index <= 12; index++) {
      expect(
        find.byKey(
          Key('s01-l2-counter-prop-${index.toString().padLeft(2, '0')}'),
        ),
        findsOneWidget,
      );
    }
    for (var index = 1; index <= 20; index++) {
      expect(
        find.byKey(
          Key('s01-l2-counter-small-prop-${index.toString().padLeft(2, '0')}'),
        ),
        findsOneWidget,
      );
    }
    for (var index = 1; index <= 6; index++) {
      expect(
        find.byKey(
          Key('s01-l2-floor-prop-${index.toString().padLeft(2, '0')}'),
        ),
        findsOneWidget,
      );
    }
    expect(
      tester.getRect(find.byKey(const Key('s01-l2-counter-prop-12'))).top,
      lessThan(0.3 * 720),
      reason: 'The hanging lamp shade must remain at ceiling height.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 street traffic moves through the shop window', (
    tester,
  ) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 1280,
            height: 720,
            child: GrowshopSceneStage(
              registry: registry,
              hourOfDay: 12,
              catalogueLabel: 'Katalog',
              tentsLabel: 'Growzelte',
              seedshopLabel: 'Seedshop',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final vehicle = find.byKey(const Key('s01-l0-vehicle-car-mint'));
    final pedestrian = find.byKey(const Key('s01-l0-pedestrian-coffee'));
    expect(vehicle, findsOneWidget);
    expect(pedestrian, findsOneWidget);
    final vehicleRect = tester.getRect(
      find.ancestor(of: vehicle, matching: find.byType(Positioned)).first,
    );
    final pedestrianRect = tester.getRect(
      find.ancestor(of: pedestrian, matching: find.byType(Positioned)).first,
    );
    expect(vehicleRect.bottom, closeTo(738 / 1080 * 720, 0.5));
    expect(pedestrianRect.bottom, closeTo(756 / 1080 * 720, 0.5));
    expect(vehicleRect.height, greaterThan(pedestrianRect.height));
    final start = tester.getTopLeft(vehicle);
    await tester.pump(const Duration(seconds: 3));
    final end = tester.getTopLeft(vehicle);

    expect(end.dx, greaterThan(start.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 scene viewport remains valid on phone and tablet sizes', (
    tester,
  ) async {
    final registry = await loadRegistry();
    for (final size in [const Size(390, 844), const Size(1024, 768)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: WalkerCharacter(
                characterSprite: const SizedBox.shrink(),
                walkablePolygon: const [
                  Offset(0.03, 0.78),
                  Offset(0.97, 0.78),
                  Offset(1, 0.98),
                  Offset(0, 0.98),
                ],
                foreground: GrowshopSceneForeground(
                  registry: registry,
                  hourOfDay: 20,
                  animate: false,
                ),
                child: GrowshopSceneStage(
                  registry: registry,
                  hourOfDay: 20,
                  catalogueLabel: 'Katalog',
                  tentsLabel: 'Growzelte',
                  seedshopLabel: 'Seedshop',
                  animate: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('S01 renders counter occlusion and L3/L4 above the player', (
    tester,
  ) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1280,
          height: 720,
          child: WalkerCharacter(
            characterSprite: const SizedBox.shrink(),
            foreground: GrowshopSceneForeground(
              registry: registry,
              hourOfDay: 12,
              animate: false,
            ),
            child: GrowshopSceneStage(
              registry: registry,
              hourOfDay: 12,
              catalogueLabel: 'Katalog',
              tentsLabel: 'Growzelte',
              seedshopLabel: 'Seedshop',
              animate: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    for (final key in [
      's01-l2-counter-front-occlusion',
      's01-l2-counter-front-occlusion-image',
      's01-l3-door',
      's01-l3-security-camera',
      's01-l3-door-sensor',
      's01-l4-ceiling-light',
      's01-l4-tent-light',
      's01-l4-window-weather-light',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: 'Missing $key');
    }
    expect(find.byKey(const Key('s01-l3-door-bell')), findsNothing);
    expect(
      registry.findAnimationFrames('S01_growshop', 'door_security_trans_g01_f'),
      hasLength(4),
    );
    expect(
      registry.findAnimationFrames('S01_growshop', 'door_security_trans_g02_f'),
      hasLength(4),
    );
    expect(
      registry.findAnimationFrames('S01_growshop', 'door_security_trans_g03_f'),
      hasLength(4),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 door visibility follows its open state', (tester) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pumpForeground({required bool doorOpen}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 1280,
            height: 720,
            child: GrowshopSceneForeground(
              registry: registry,
              hourOfDay: 12,
              animate: false,
              doorOpen: doorOpen,
              layoutConfig: cachedLayout,
              variationSeed: 7,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    final door = find.byKey(const Key('s01-l3-door'));
    final doorOpacity = find.ancestor(of: door, matching: find.byType(Opacity));

    await pumpForeground(doorOpen: false);
    expect(door, findsOneWidget);
    expect(doorOpacity, findsOneWidget);
    expect(tester.widget<Opacity>(doorOpacity).opacity, 0);

    await pumpForeground(doorOpen: true);
    expect(door, findsOneWidget);
    expect(doorOpacity, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 weather and disco modes select their own approved FX', (
    tester,
  ) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pumpForeground({
      GrowshopSceneWeather weather = GrowshopSceneWeather.clear,
      bool discoMode = false,
      int fxVariant = 0,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 1280,
            height: 720,
            child: GrowshopSceneForeground(
              registry: registry,
              hourOfDay: 12,
              animate: false,
              weather: weather,
              discoMode: discoMode,
              fxVariant: fxVariant,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpForeground(weather: GrowshopSceneWeather.rain);
    final rain = tester.widget<Image>(
      find.byKey(const Key('s01-l4-window-weather-light')),
    );
    expect(
      (rain.image as AssetImage).assetName,
      contains('window_rain_streaks_full.webp'),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('s01-l4-window-weather-light')),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );

    await pumpForeground(weather: GrowshopSceneWeather.snow);
    final snow = tester.widget<Image>(
      find.byKey(const Key('s01-l4-window-weather-light')),
    );
    expect(
      (snow.image as AssetImage).assetName,
      contains('window_snow_a_full.webp'),
    );

    await pumpForeground(discoMode: true);
    final disco = tester.widget<Image>(
      find.byKey(const Key('s01-l4-ceiling-light')),
    );
    expect(
      (disco.image as AssetImage).assetName,
      contains('lights_ceiling_disco_a_full.webp'),
    );

    await pumpForeground(weather: GrowshopSceneWeather.rain, fxVariant: 2);
    final rainVariant = tester.widget<Image>(
      find.byKey(const Key('s01-l4-window-weather-light')),
    );
    expect(
      (rainVariant.image as AssetImage).assetName,
      contains('window_rain_streaks_c_full.webp'),
    );

    await pumpForeground(weather: GrowshopSceneWeather.snow, fxVariant: 1);
    final snowVariant = tester.widget<Image>(
      find.byKey(const Key('s01-l4-window-weather-light')),
    );
    expect(
      (snowVariant.image as AssetImage).assetName,
      contains('window_snow_b_full.webp'),
    );

    await pumpForeground(discoMode: true, fxVariant: 1);
    final discoVariant = tester.widget<Image>(
      find.byKey(const Key('s01-l4-ceiling-light')),
    );
    final flareVariant = tester.widget<Image>(
      find.byKey(const Key('s01-l4-tent-light')),
    );
    expect(
      (discoVariant.image as AssetImage).assetName,
      contains('lights_ceiling_disco_b_full.webp'),
    );
    expect(
      (flareVariant.image as AssetImage).assetName,
      contains('tent_magenta_flare_b_full.webp'),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('s01-l4-ceiling-light')),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );

    final layout = cachedLayout;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1280,
          height: 720,
          child: GrowshopSceneForeground(
            registry: registry,
            hourOfDay: 12,
            animate: false,
            layoutConfig: layout,
            variationSeed: 17,
          ),
        ),
      ),
    );
    await tester.pump();
    final glowOpacity = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byKey(const Key('s01-l4-tent-light')),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(glowOpacity.opacity, 0.45);
    expect(
      find.ancestor(
        of: find.byKey(const Key('s01-l4-ceiling-light')),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 selects explicit cat, customer, poster and tent states', (
    tester,
  ) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1280,
          height: 720,
          child: GrowshopSceneStage(
            registry: registry,
            hourOfDay: 12,
            catalogueLabel: 'Katalog',
            tentsLabel: 'Growzelte',
            seedshopLabel: 'Seedshop',
            animate: false,
            catMode: GrowshopCatMode.groomSettle,
            customerMode: GrowshopCustomerMode.idle,
            customerVariant: 2,
            posterLeftIndex: 8,
            posterRightIndex: 12,
            tentDemoVariant: 1,
            drinkVariant: 2,
            shopkeeperStaticState: 5,
          ),
        ),
      ),
    );
    await tester.pump();

    final tent = tester.widget<Image>(
      find.byKey(const Key('s01-l2-tent-demo')),
    );
    final customer = tester.widget<Image>(
      find.byKey(const Key('s01-l2-customer-hoodie')),
    );
    final cat = tester.widget<Image>(find.byKey(const Key('s01-l2-cat')));
    final poster = tester.widget<Image>(
      find.byKey(const Key('s01-l2-wall-poster-01')),
    );
    final shopkeeper = tester.widget<Image>(
      find.byKey(const Key('s01-l2-shopkeeper-body')),
    );
    final drink = tester.widget<Image>(find.byKey(const Key('s01-l2-mug-03')));

    expect(
      (tent.image as AssetImage).assetName,
      contains('tent_demo_01_trans'),
    );
    expect(find.byKey(const Key('s01-l2-animated-prop-dwc')), findsNothing);
    expect(
      (customer.image as AssetImage).assetName,
      contains('customers_a_03'),
    );
    expect(
      (cat.image as AssetImage).assetName,
      contains('cat_groom_settle_trans'),
    );
    expect(
      (poster.image as AssetImage).assetName,
      contains('wall_posters_chalk_12'),
    );
    expect(
      (shopkeeper.image as AssetImage).assetName,
      contains('shopkeeper_states_b_03'),
    );
    expect(
      (drink.image as AssetImage).assetName,
      contains('mug_steam_trans_g03_f01'),
    );
    expect(
      tester.getRect(find.byKey(const Key('s01-l2-cat'))).top,
      greaterThan(0.8 * 720),
      reason: 'The shop cat is placed on the floor, not over the counter.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 interaction hotspots match counter, tent and door bounds', (
    tester,
  ) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1280,
          height: 720,
          child: GrowshopSceneStage(
            registry: registry,
            hourOfDay: 12,
            catalogueLabel: 'Katalog',
            tentsLabel: 'Growzelte',
            seedshopLabel: 'Seedshop',
            animate: false,
            onTapCatalogue: () {},
            onTapTents: () {},
            onTapSeedshop: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    final counter = tester.getRect(
      find.byKey(const Key('s01-hotspot-terminal')),
    );
    final tent = tester.getRect(find.byKey(const Key('s01-hotspot-tents')));
    final door = tester.getRect(find.byKey(const Key('s01-hotspot-seedshop')));

    expect(counter.left, closeTo(0.340 * 1280, 0.5));
    expect(counter.top, closeTo(0.480 * 720, 0.5));
    expect(tent.left, closeTo(0.012 * 1280, 0.5));
    expect(door.left, closeTo(0.82 * 1280, 0.5));
    expect(door.top, closeTo(0.39 * 720, 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 closed tent hides its DWC bucket and glow', (tester) async {
    final registry = await loadRegistry();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1280,
          height: 720,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GrowshopSceneStage(
                registry: registry,
                hourOfDay: 12,
                catalogueLabel: 'Katalog',
                tentsLabel: 'Growzelte',
                seedshopLabel: 'Seedshop',
                tentDemoVariant: 1,
                animate: false,
              ),
              GrowshopSceneForeground(
                registry: registry,
                hourOfDay: 12,
                tentLightsOn: false,
                animate: false,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('s01-l2-animated-prop-dwc')), findsNothing);
    expect(find.byKey(const Key('s01-l4-tent-light')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 runtime fits smartphone and tablet viewports', (
    tester,
  ) async {
    final registry = await loadRegistry();
    const viewports = [Size(390, 844), Size(1024, 768)];
    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: viewport.width,
            height: viewport.height,
            child: WalkerCharacter(
              characterSprite: const SizedBox.shrink(),
              walkablePolygon: const [
                Offset(0.03, 0.78),
                Offset(0.97, 0.78),
                Offset(1, 0.98),
                Offset(0, 0.98),
              ],
              foreground: GrowshopSceneForeground(
                registry: registry,
                hourOfDay: 15,
                animate: false,
              ),
              child: GrowshopSceneStage(
                registry: registry,
                hourOfDay: 15,
                catalogueLabel: 'Katalog',
                tentsLabel: 'Growzelte',
                seedshopLabel: 'Seedshop',
                animate: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(find.byKey(const Key('s01-growshop-foreground')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
  });

  testWidgets(
    'S01 data-driven layout changes with visit seed without customer clones',
    (tester) async {
      final registry = await loadRegistry();
      final layout = cachedLayout;
      final missingLayout = await scene_layout.SceneLayoutConfig.loadFromBundle(
        scene_layout.SceneLayoutConfig.assetPath,
        bundle: _MissingAssetBundle(),
      );

      expect(missingLayout, same(scene_layout.SceneLayoutConfig.fallback));
      expect(layout.sceneId, 'S01_growshop');
      expect(layout.canvasWidth, 1920);
      expect(layout.canvasHeight, 1080);
      expect(
        layout
            .slotById('shopkeeper_behind_counter')!
            .maxSpriteWidthFor('clip:shopkeeper_upper_idle'),
        210,
      );
      expect(
        layout
            .slotById('shopkeeper_behind_counter')!
            .maxSpriteHeightFor('clip:shopkeeper_upper_idle'),
        270,
      );
      expect(
        layout
            .slotById('floor_left_demo_prop')!
            .maxSpriteWidthFor('clip:dwc_bucket'),
        145,
      );
      expect(
        layout
            .slotById('floor_left_demo_prop')!
            .maxSpriteHeightFor('clip:dwc_bucket'),
        90,
      );
      expect(
        layout
            .slotById('counter_pos_register')!
            .sizeClassFor('cell:counter_props_s:r0_c0'),
        'xs',
      );
      expect(
        layout
            .slotById('floor_left_demo_prop')!
            .sizeClassFor('clip:dwc_bucket'),
        's',
      );
      expect(
        layout
            .slotById('customer_browse_left')!
            .sizeClassFor('clip:customer_hoodie_browse'),
        'l',
      );
      expect(
        layout
            .slotById('corner_left_demo_tent')!
            .sizeClassFor('cell:tent_demo:r0_c0'),
        'xl',
      );
      expect(
        layout
            .slotById('shop_glass_door')!
            .maxSpriteWidthFor('clip:glass_door'),
        303,
      );
      expect(
        layout
            .slotById('shop_glass_door')!
            .maxSpriteHeightFor('clip:glass_door'),
        480,
      );
      expect(layout.slotById('shop_glass_door')!.x, 1662);
      expect(layout.slotById('shop_glass_door')!.y, 856);
      expect(layout.slotById('shop_glass_door')!.scale, 1);
      expect(
        layout
            .slotById('wall_chalkboard')!
            .maxSpriteWidthFor('cell:wall_posters_chalk:r1_c0'),
        300,
      );
      expect(
        layout
            .slotById('wall_poster')!
            .maxSpriteWidthFor('cell:wall_posters_chalk:r0_c0'),
        125,
      );
      expect(layout.slots, hasLength(27));
      expect(layout.fxLayer, 'l4_fx_light');
      expect(layout.fxBlendMode, 'screen');

      final shelf = layout.resolveCellReference(
        'cell:shelf_set_a:r0_c0',
        registry,
      );
      expect(shelf?.file, contains('shelf_set_a_01_trans.webp'));

      final clipReferences = <String>[
        'clip:dwc_bucket',
        'clip:clip_fan',
        'clip:climate_controller',
        'clip:humidifier',
        'clip:coffee',
        'clip:cola',
        'clip:water',
        'clip:orange_soda',
        'clip:glass_door',
        'clip:security_cam',
        'clip:door_sensor',
      ];
      for (final reference in clipReferences) {
        expect(
          layout.resolveReference(reference, registry),
          hasLength(greaterThan(0)),
          reason: 'Unresolved layout reference: $reference',
        );
      }
      expect(
        layout.resolveFxPresetFrames('ceiling_normal', registry),
        hasLength(1),
      );
      expect(
        layout.selectMovingTracks(registry: registry, seed: 11),
        hasLength(2),
      );

      List<scene_layout.SceneLayoutPlacement> placementsFor(int seed) {
        return layout.selectPlacements(
          registry: registry,
          seed: seed,
          demoTentOpen: true,
        );
      }

      List<scene_layout.SceneLayoutPlacement> customersFor(
        List<scene_layout.SceneLayoutPlacement> placements,
      ) => placements
          .where(
            (placement) => placement.slot.slotId.startsWith('customer_browse_'),
          )
          .toList();

      int? firstSeed;
      List<scene_layout.SceneLayoutPlacement>? firstPlacements;
      for (var seed = 0; seed < 1000; seed++) {
        final candidate = placementsFor(seed);
        if (customersFor(candidate).length == 2) {
          firstSeed = seed;
          firstPlacements = candidate;
          break;
        }
      }
      expect(firstSeed, isNotNull);
      final seedA = firstSeed!;
      final selectedFirstPlacements = firstPlacements!;
      final shopkeeperPlacements = selectedFirstPlacements
          .where((placement) => placement.slot.slotId.startsWith('shopkeeper_'))
          .toList();
      expect(shopkeeperPlacements.map((placement) => placement.slot.slotId), [
        'shopkeeper_behind_counter',
      ]);
      final firstSignature = selectedFirstPlacements
          .map((placement) => '${placement.slot.slotId}:${placement.reference}')
          .toList();

      int? secondSeed;
      List<scene_layout.SceneLayoutPlacement>? secondPlacements;
      for (var seed = seedA + 1; seed < 1000; seed++) {
        final candidate = placementsFor(seed);
        final signature = candidate
            .map(
              (placement) => '${placement.slot.slotId}:${placement.reference}',
            )
            .toList();
        if (customersFor(candidate).length == 2 &&
            signature.toString() != firstSignature.toString()) {
          secondSeed = seed;
          secondPlacements = candidate;
          break;
        }
      }
      expect(secondSeed, isNotNull);
      final seedB = secondSeed!;
      final selectedSecondPlacements = secondPlacements!;
      final secondSignature = selectedSecondPlacements
          .map((placement) => '${placement.slot.slotId}:${placement.reference}')
          .toList();
      expect(secondSignature, isNot(equals(firstSignature)));

      for (final placements in [
        selectedFirstPlacements,
        selectedSecondPlacements,
      ]) {
        final customers = customersFor(placements);
        expect(customers, hasLength(2));
        expect(
          customers
              .map((placement) => placement.frames.first.file)
              .toSet()
              .length,
          customers.length,
          reason: 'Visible customers must not use duplicate source images.',
        );
      }

      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<Set<String>> renderSeed(int seed) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: 1280,
                height: 720,
                child: GrowshopSceneStage(
                  registry: registry,
                  hourOfDay: 12,
                  catalogueLabel: 'Katalog',
                  tentsLabel: 'Growzelte',
                  seedshopLabel: 'Seedshop',
                  animate: false,
                  layoutConfig: layout,
                  variationSeed: seed,
                  onTapCatalogue: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('s01-l2-shopkeeper-body')), findsNothing);
        expect(
          find.byKey(const Key('s01-l2-shopkeeper-upper')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('s01-l0-window-backdrop-clip')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('s01-l0-window-backdrop-clip')),
            matching: find.byKey(const Key('s01-l0-track-street_vehicles')),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widgetList<Image>(find.byType(Image))
              .where(
                (image) => (image.image as AssetImage).assetName.endsWith(
                  'terminal_wall_trans.webp',
                ),
              ),
          isEmpty,
        );
        final terminalRect = tester.getRect(
          find.byKey(const Key('s01-l3-ordering-terminal')),
        );
        expect(terminalRect.width, lessThan(100));
        expect(terminalRect.left, closeTo(880 / 1920 * 1280, 0.5));
        expect(terminalRect.top, closeTo(614 / 1920 * 1280, 0.5));
        expect(find.byKey(const Key('s01-l2-shopkeeper-body')), findsNothing);
        expect(find.byKey(const Key('s01-hotspot-terminal')), findsOneWidget);
        final terminalHotspotRect = tester.getRect(
          find.byKey(const Key('s01-hotspot-terminal')),
        );
        expect(terminalHotspotRect.overlaps(terminalRect), isTrue);
        expect(
          find.byKey(const Key('s01-l2-shopkeeper-upper')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        return tester
            .widgetList<Image>(find.byType(Image))
            .map((image) => (image.image as AssetImage).assetName)
            .toSet();
      }

      final firstRenderedAssets = await renderSeed(seedA);
      final secondRenderedAssets = await renderSeed(seedB);
      expect(firstRenderedAssets, isNotEmpty);
      expect(secondRenderedAssets, isNot(equals(firstRenderedAssets)));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            fit: StackFit.expand,
            children: [
              GrowshopSceneStage(
                registry: registry,
                hourOfDay: 12,
                catalogueLabel: 'Katalog',
                tentsLabel: 'Growzelte',
                seedshopLabel: 'Seedshop',
                animate: false,
                tentDemoVariant: 1,
                layoutConfig: layout,
                variationSeed: seedA,
              ),
              GrowshopSceneForeground(
                registry: registry,
                hourOfDay: 12,
                animate: false,
                tentDemoVariant: 1,
                layoutConfig: layout,
                variationSeed: 11,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('s01-l2-animated-prop-dwc')), findsNothing);
      expect(find.byKey(const Key('s01-l4-tent-light')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

final class _MissingAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('Missing test asset: $key');
  }
}
