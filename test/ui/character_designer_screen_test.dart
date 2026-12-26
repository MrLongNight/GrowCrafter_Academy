// dart format off
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/ui/character/character_designer_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _waitForDesigner(WidgetTester tester) async {
  for (var attempt = 0; attempt < 160; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(const Key('wardrobe-character-stage')).evaluate().isNotEmpty) {
      break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString(
      'game_assets/runtime/data/character_wardrobe_catalog.json',
    );
    await rootBundle.load(
      'game_assets/runtime/characters/modular_humanoid_v1.glb',
    );
  });

  testWidgets('switches wardrobe categories and body type', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CharacterAppearanceProfile? saved;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: CharacterDesignerScreen(onSaved: (value) => saved = value),
      ),
    ));
    await _waitForDesigner(tester);
    expect(find.text('Charakter-Designer & Kleiderschrank'), findsOneWidget);
    for (final action in [
      'idle',
      'walk',
      'run',
      'inspect',
      'wave',
      'water_plant',
      'harvest',
      'celebrate',
    ]) {
      expect(find.byKey(Key('wardrobe-animation-$action')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('wardrobe-animation-wave')));
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-category-1')));
    await tester.pumpAndSettle();
    expect(find.text('Haar- und Mützenfarbe'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wardrobe-category-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weiblich'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-save')));
    await tester.pumpAndSettle();
    expect(saved?.bodyType, CharacterBodyType.female);
  });


  testWidgets('keeps every wardrobe category fully visible', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: CharacterDesignerScreen()),
    ));
    await _waitForDesigner(tester);
    for (var index = 0; index < 5; index++) {
      final category = find.byKey(Key('wardrobe-category-$index'));
      expect(category, findsOneWidget);
      expect(tester.getRect(category).isEmpty, isFalse);
      expect(tester.getRect(category).right, lessThanOrEqualTo(1280));
    }
    await tester.tap(find.byKey(const Key('wardrobe-category-4')));
    await tester.pumpAndSettle();
    expect(find.text('Akademie-Abzeichen'), findsOneWidget);
  });

  testWidgets('previews a locked course badge without saving it', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CharacterAppearanceProfile? saved;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: CharacterDesignerScreen(onSaved: (value) => saved = value),
      ),
    ));
    await _waitForDesigner(tester);
    final category4 = find.byKey(const Key('wardrobe-category-4'));
    await tester.ensureVisible(category4);
    await tester.pumpAndSettle();
    await tester.tap(category4);
    await tester.pumpAndSettle();
    final badge = find.byKey(const Key('wardrobe-badge-badge_seedling_starter'));
    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      badge,
      200,
      scrollable: listScrollable,
    );
    await tester.tap(badge);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('wardrobe-color-accent-${0xFF4F9D69}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wardrobe-modular-character')), findsOneWidget);
    expect(find.text('Nur Vorschau – nicht gespeichert'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wardrobe-save')));
    await tester.pumpAndSettle();
    expect(saved?.chestBadgeId, isNull);
  });

  testWidgets('shows the transparent pack preview sheet and applies the outfit', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: CharacterDesignerScreen()),
    ));
    await _waitForDesigner(tester);
    final pack = find.byKey(const Key('wardrobe-pack-pack_urban_hydro_lab'));
    await tester.ensureVisible(pack);
    await tester.tap(pack);
    await tester.pumpAndSettle();
    expect(find.text('Komplettes Kosmetik-Set · Fairer Festpreis · 0 % Spielvorteile'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wardrobe-pack-preview-pack_urban_hydro_lab')));
    await tester.pumpAndSettle();
    expect(find.text('Nur Vorschau – nicht gespeichert'), findsOneWidget);
  });

  testWidgets('saves the edited appearance through the save action', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CharacterAppearanceProfile? saved;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: CharacterDesignerScreen(onSaved: (value) => saved = value),
      ),
    ));
    await _waitForDesigner(tester);
    await tester.tap(find.byKey(const Key('wardrobe-category-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-item-top_tshirt')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-save')));
    await tester.pumpAndSettle();
    expect(saved?.selectedItemIds[WardrobeSlot.top], 'top_tshirt');
  });
}
// dart format on
