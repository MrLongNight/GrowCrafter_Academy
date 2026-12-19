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

    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);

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
      's01-l2-mug-coffee',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: 'Missing $key');
    }

    expect(find.byType(Image), findsAtLeastNWidgets(60));
    expect(tester.takeException(), isNull);
  });

  testWidgets('S01 street traffic moves through the shop window', (
    tester,
  ) async {
    final registry = await loadRegistry();
    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);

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
      await tester.view.setPhysicalSize(size);
      await tester.view.setDevicePixelRatio(1);
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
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
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tester.view.resetPhysicalSize();
  });

  testWidgets('S01 renders counter occlusion and L3/L4 above the player', (
    tester,
  ) async {
    final registry = await loadRegistry();
    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);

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
    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);

    Future<void> pumpForeground({
      GrowshopSceneWeather weather = GrowshopSceneWeather.clear,
      bool discoMode = false,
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
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpForeground(weather: GrowshopSceneWeather.rain);
    var rain = tester.widget<Image>(
      find.byKey(const Key('s01-l4-window-weather-light')),
    );
    expect(
      (rain.image as AssetImage).assetName,
      contains('window_rain_streaks_full.webp'),
    );

    await pumpForeground(weather: GrowshopSceneWeather.snow);
    var snow = tester.widget<Image>(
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
    expect(tester.takeException(), isNull);
  });

}
