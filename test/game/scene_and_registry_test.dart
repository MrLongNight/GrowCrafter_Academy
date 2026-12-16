import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late final AssetRegistry s01Registry;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    s01Registry = await AssetRegistry.loadFromBundle();
  });

  group('AssetRegistry', () {
    test('loads all 298 approved S01_growshop assets from manifest.json', () {
      final registry = s01Registry;
      expect(registry.schemaVersion, 3);
      final s01 = registry.entriesForScene('S01_growshop');
      expect(s01, hasLength(298));

      final cleanplate = registry.findSceneFile(
        'S01_growshop',
        'cleanplate_full.webp',
      );
      expect(cleanplate, isNotNull);
      expect(cleanplate!.layer, 'l1_base');
      expect(cleanplate.isApproved, isTrue);

      final shopkeeperFrames = registry.findAnimationFrames(
        'S01_growshop',
        'shopkeeper_upper_idle_trans_f',
      );
      expect(shopkeeperFrames, hasLength(8));

      final ceilingLight = registry.findSceneFile(
        'S01_growshop',
        'lights_ceiling_on_full.webp',
      );
      expect(ceilingLight?.blendMode, 'screen');
      expect(ceilingLight?.layer, 'l4_fx_light');

      // Scenes without imported assets degrade cleanly to empty lists.
      expect(registry.entriesForScene('S02_seedshop'), isEmpty);
      expect(
        registry.findSceneFile('S02_seedshop', 'cleanplate_full.webp'),
        isNull,
      );
    });
  });

  group('SceneViewport & SceneManager', () {
    test(
      'preserves 16:9 aspect ratio in landscape and portrait containers',
      () {
        final wide = SceneViewport.fitReferenceRect(const Size(2400, 1080));
        expect(wide.width, closeTo(1920, 0.01));
        expect(wide.height, closeTo(1080, 0.01));
        expect(wide.left, closeTo(240, 0.01));

        final tall = SceneViewport.fitReferenceRect(const Size(960, 1080));
        expect(tall.width, closeTo(960, 0.01));
        expect(tall.height, closeTo(540, 0.01));
        expect(tall.top, closeTo(270, 0.01));

        expect(SceneViewport.fitReferenceRect(Size.zero), Rect.zero);
      },
    );

    test('tracks scene transitions and day periods deterministically', () {
      final manager = SceneManager();
      expect(manager.activeScene, SceneId.s05SchlafzimmerGrowzelt);
      expect(manager.transitionTo(SceneId.s01Growshop), isTrue);
      expect(manager.transitionTo(SceneId.s01Growshop), isFalse);
      expect(manager.activeScene, SceneId.s01Growshop);

      expect(SceneManager.dayPeriodForHour(10), SceneDayPeriod.day);
      expect(SceneManager.dayPeriodForHour(19), SceneDayPeriod.evening);
      expect(SceneManager.dayPeriodForHour(23), SceneDayPeriod.night);
      expect(SceneManager.dayPeriodForHour(3), SceneDayPeriod.night);
    });
  });

  group('GrowshopSceneStage', () {
    testWidgets('renders S01 layers and triggers interactive hotspots', (
      tester,
    ) async {
      final registry = s01Registry;
      var tentsTapped = false;
      var counterTapped = false;
      var seedshopTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                child: GrowshopSceneStage(
                  registry: registry,
                  hourOfDay: 14,
                  animate: false,
                  catalogueLabel: 'Counter',
                  tentsLabel: 'Tents',
                  seedshopLabel: 'Seedshop',
                  onTapCatalogue: () => counterTapped = true,
                  onTapTents: () => tentsTapped = true,
                  onTapSeedshop: () => seedshopTapped = true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(find.byKey(const Key('s01-l0-sky')), findsOneWidget);
      expect(find.byKey(const Key('s01-l1-cleanplate')), findsOneWidget);
      expect(find.byKey(const Key('s01-l2-tent')), findsOneWidget);
      expect(find.byKey(const Key('s01-l2-shopkeeper')), findsOneWidget);
      expect(find.byKey(const Key('s01-l4-ceiling')), findsOneWidget);
      expect(find.byKey(const Key('s01-l4-sunbeams')), findsOneWidget);
      expect(find.byKey(const Key('s01-growshop-fallback')), findsNothing);

      await tester.tap(find.byKey(const Key('s01-hotspot-tents')));
      await tester.tap(find.byKey(const Key('s01-hotspot-counter')));
      await tester.tap(find.byKey(const Key('s01-hotspot-seedshop')));
      await tester.pump();

      expect(tentsTapped, isTrue);
      expect(counterTapped, isTrue);
      expect(seedshopTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders safe fallback when manifest has no S01 assets', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GrowshopSceneStage(
              registry: AssetRegistry.empty,
              hourOfDay: 22,
              animate: false,
              catalogueLabel: 'Counter',
              tentsLabel: 'Tents',
              seedshopLabel: 'Seedshop',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('s01-growshop-fallback')), findsOneWidget);
      expect(find.byKey(const Key('s01-l1-cleanplate')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
