import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('city map shows the imported artwork and active destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {
            SceneId.s01Growshop: 'Growshop',
            SceneId.s02Seedshop: 'Seedshop',
            SceneId.s03Wohnzimmer: 'Home',
            SceneId.s05Stadtstrasse01: 'Residential street',
            SceneId.s06Stadtstrasse02: 'Shopping street',
            SceneId.s07Balkon: 'Balcony',
            SceneId.s08Stadtpark: 'City park',
            SceneId.s09JobLager: 'Warehouse',
            SceneId.s10Entsorgung: 'Disposal',
          },
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          backLabel: 'Back',
          onBack: () {},
          onSelect: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('city-map-destination-s01Growshop')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('city-map-destination-s02Seedshop')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('city-map-destination-s09JobLager')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s05Stadtstrasse01')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s06Stadtstrasse02')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s07Balkon')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s08Stadtpark')),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(find.byKey(const Key('city-map-destination-s08Stadtpark')))
          .height,
      greaterThanOrEqualTo(48),
    );
    expect(
      find.byKey(const Key('city-map-destination-s10Entsorgung')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'integrated city scenes are selectable while pending scenes stay locked',
    (tester) async {
      SceneId? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: CityMapScreen(
            sceneLabels: const {
              SceneId.s05Stadtstrasse01: 'Residential street',
              SceneId.s06Stadtstrasse02: 'Shopping street',
              SceneId.s07Balkon: 'Balcony',
              SceneId.s08Stadtpark: 'City park',
              SceneId.s09JobLager: 'Warehouse',
            },
            disabledReasons: const {
              SceneId.s07Balkon: 'Artwork pending',
              SceneId.s09JobLager: 'Artwork pending',
            },
            currentScene: SceneId.s03Wohnzimmer,
            title: 'City map',
            backLabel: 'Back',
            onBack: () {},
            onSelect: (scene) => selected = scene,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final scene in [SceneId.s07Balkon, SceneId.s09JobLager]) {
        expect(
          find.byKey(Key('city-map-destination-${scene.name}')),
          findsNothing,
        );
      }
      expect(selected, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('integrated destinations can be selected', (tester) async {
    final selected = <SceneId>[];
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {
            SceneId.s01Growshop: 'Growshop',
            SceneId.s02Seedshop: 'Seedshop',
            SceneId.s08Stadtpark: 'City park',
          },
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          backLabel: 'Back',
          onBack: () {},
          onSelect: selected.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final scene in [
      SceneId.s01Growshop,
      SceneId.s02Seedshop,
      SceneId.s08Stadtpark,
    ]) {
      await tester.tap(find.byKey(Key('city-map-destination-${scene.name}')));
    }

    expect(selected, [
      SceneId.s01Growshop,
      SceneId.s02Seedshop,
      SceneId.s08Stadtpark,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('city map stays within phone and tablet landscape layouts', (
    tester,
  ) async {
    for (final size in [const Size(640, 360), const Size(1280, 720)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: CityMapScreen(
              sceneLabels: const {
                SceneId.s01Growshop: 'Growshop',
                SceneId.s02Seedshop: 'Seedshop',
                SceneId.s03Wohnzimmer: 'Home',
                SceneId.s05Stadtstrasse01: 'Residential street',
                SceneId.s06Stadtstrasse02: 'Shopping street',
                SceneId.s07Balkon: 'Balcony',
                SceneId.s08Stadtpark: 'City park',
                SceneId.s09JobLager: 'Warehouse',
                SceneId.s10Entsorgung: 'Disposal',
              },
              disabledReasons: const {
                SceneId.s07Balkon: 'Artwork pending',
                SceneId.s09JobLager: 'Artwork pending',
                SceneId.s10Entsorgung: 'Artwork pending',
              },
              currentScene: SceneId.s03Wohnzimmer,
              title: 'City map',
              backLabel: 'Back',
              onBack: () {},
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('locked disposal destination cannot be selected', (tester) async {
    SceneId? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {SceneId.s10Entsorgung: 'Disposal'},
          disabledReasons: const {
            SceneId.s10Entsorgung: 'Requires more than 50 g.',
          },
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          backLabel: 'Back',
          onBack: () {},
          onSelect: (scene) => selected = scene,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('city-map-destination-s10Entsorgung')),
      findsNothing,
    );

    expect(selected, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('city map character control opens the wardrobe', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {},
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          onSelect: (_) {},
          characterLabel: 'Character',
          onOpenCharacterDesigner: () => opened = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('city-map-character')));
    await tester.pump();

    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('city map back and destination controls invoke their callbacks', (
    tester,
  ) async {
    SceneId? selected;
    var backed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {SceneId.s01Growshop: 'Growshop'},
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          backLabel: 'Back',
          onBack: () => backed = true,
          onSelect: (scene) => selected = scene,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('city-map-destination-s01Growshop')));
    await tester.pump();
    expect(selected, SceneId.s01Growshop);

    await tester.tap(find.byKey(const Key('city-map-back')));
    await tester.pump();
    expect(backed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'default scene status keeps S08 playable and pending scenes locked',
    (tester) async {
      final selected = <SceneId>[];
      await tester.pumpWidget(
        MaterialApp(
          home: CityMapScreen(
            sceneLabels: const {
              SceneId.s07Balkon: 'Balcony',
              SceneId.s08Stadtpark: 'City park',
              SceneId.s09JobLager: 'Warehouse',
              SceneId.s10Entsorgung: 'Disposal',
            },
            currentScene: SceneId.s03Wohnzimmer,
            title: 'City map',
            onSelect: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final scene in [
        SceneId.s07Balkon,
        SceneId.s09JobLager,
        SceneId.s10Entsorgung,
      ]) {
        expect(
          find.byKey(Key('city-map-destination-${scene.name}')),
          findsNothing,
        );
      }
      await tester.tap(
        find.byKey(const Key('city-map-destination-s08Stadtpark')),
      );

      expect(selected, [SceneId.s08Stadtpark]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'an assets-missing override disables an otherwise playable scene',
    (tester) async {
      SceneId? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: CityMapScreen(
            sceneLabels: const {SceneId.s08Stadtpark: 'City park'},
            sceneStatuses: const {
              SceneId.s08Stadtpark: SceneRuntimeStatus.assetsMissing,
            },
            currentScene: SceneId.s03Wohnzimmer,
            title: 'City map',
            onSelect: (scene) => selected = scene,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('city-map-destination-s08Stadtpark')),
        findsNothing,
      );
      expect(selected, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('city destination pins use calibrated city master coordinates', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {
            SceneId.s01Growshop: 'Growshop',
            SceneId.s02Seedshop: 'Seedshop',
            SceneId.s03Wohnzimmer: 'Home',
            SceneId.s08Stadtpark: 'City park',
          },
          currentScene: SceneId.s03Wohnzimmer,
          title: 'City map',
          onSelect: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final mapSize = tester.getSize(find.byKey(const Key('city-map-artwork')));
    const coordinates = <SceneId, Offset>{
      SceneId.s08Stadtpark: Offset(0.24, 0.25),
      SceneId.s03Wohnzimmer: Offset(0.31, 0.67),
      SceneId.s01Growshop: Offset(0.57, 0.57),
      SceneId.s02Seedshop: Offset(0.72, 0.68),
    };

    for (final entry in coordinates.entries) {
      final destination = find.byKey(
        Key('city-map-destination-${entry.key.name}'),
      );
      expect(destination, findsOneWidget);
      final positioned = tester.widget<Positioned>(
        find.ancestor(of: destination, matching: find.byType(Positioned)).first,
      );
      expect(positioned.left, closeTo(mapSize.width * entry.value.dx, 0.1));
      expect(positioned.top, closeTo(mapSize.height * entry.value.dy, 0.1));
    }
    expect(
      find.byKey(const Key('city-map-destination-s09JobLager')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s10Entsorgung')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

}
