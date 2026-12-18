import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('city map shows the imported artwork and active destinations', (
    tester,
  ) async {
    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: CityMapScreen(
          sceneLabels: const {
            SceneId.s01Growshop: 'Growshop',
            SceneId.s02Seedshop: 'Seedshop',
            SceneId.s03Wohnzimmer: 'Home',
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
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('city-map-destination-s10Entsorgung')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('city map back and destination controls invoke their callbacks', (
    tester,
  ) async {
    SceneId? selected;
    var backed = false;
    await tester.view.setPhysicalSize(const Size(1280, 720));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
}
