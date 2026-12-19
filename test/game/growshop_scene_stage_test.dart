import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AssetRegistry> loadRegistry() => AssetRegistry.loadFromBundle();

  testWidgets('S01 composes the approved shop asset groups into the room', (
    tester,
  ) async {
    final registry = await loadRegistry();
    final entries = registry.entriesForScene('S01_growshop');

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
      entries.where((entry) => entry.anchorApplied != entry.anchorSource),
      isNotEmpty,
      reason: 'Processor anchor deviations must remain visible, not hidden.',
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
              animate: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final vehicle = find.byKey(const Key('s01-l0-vehicle-car-mint'));
    expect(vehicle, findsOneWidget);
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
                child: GrowshopSceneStage(
                  registry: registry,
                  hourOfDay: 20,
                  catalogueLabel: 'Katalog',
                  tentsLabel: 'Growzelte',
                  seedshopLabel: 'Seedshop',
                  animate: false,
                ),
                foreground: GrowshopSceneForeground(
                  registry: registry,
                  hourOfDay: 20,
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
            child: GrowshopSceneStage(
              registry: registry,
              hourOfDay: 12,
              catalogueLabel: 'Katalog',
              tentsLabel: 'Growzelte',
              seedshopLabel: 'Seedshop',
              animate: false,
            ),
            foreground: GrowshopSceneForeground(
              registry: registry,
              hourOfDay: 12,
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
      growshopS01ExcludedRetainedAssetIds,
      equals(<String>{'door_states_bell'}),
    );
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
              child: GrowshopSceneStage(
                registry: registry,
                hourOfDay: 15,
                catalogueLabel: 'Katalog',
                tentsLabel: 'Growzelte',
                seedshopLabel: 'Seedshop',
                animate: false,
              ),
              foreground: GrowshopSceneForeground(
                registry: registry,
                hourOfDay: 15,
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
}
