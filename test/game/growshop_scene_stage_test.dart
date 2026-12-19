import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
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

    expect(find.byType(Image), findsAtLeast(60));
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
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
    ]) {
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
}
