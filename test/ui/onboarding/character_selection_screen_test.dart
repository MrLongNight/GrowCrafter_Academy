import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString(
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json',
    );
  });

  test(
    'all C01 character runtime frames are approved in the asset manifest',
    () async {
      final rawManifest = await rootBundle.loadString(
        'game_assets/runtime/manifest.json',
      );
      final registry = AssetRegistry.fromJsonString(rawManifest);
      final characterEntries = registry.entries
          .where((entry) => entry.file.contains('/C01_character-male/'))
          .toList();

      expect(characterEntries, hasLength(82));
      expect(characterEntries.every((entry) => entry.isApproved), isTrue);
      expect(
        characterEntries.any(
          (entry) => entry.file == C01CharacterSprite.assetPath,
        ),
        isTrue,
      );
    },
  );

  testWidgets('returns the single MVP character id on continue', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CharacterSelectionScreen(
          initialAppearance: const {},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    expect(
      tester
          .getSize(find.byKey(const Key('c01-character-preview-viewport')))
          .height,
      190,
    );
    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    expect(continueButton, findsOneWidget);
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();

    expect(selectedAppearance, {'characterId': 'mvp_grower'});
    expect(find.byType(C01CharacterSprite), findsOneWidget);
    expect(
      find.byKey(const Key('c01-character-idle-animation')),
      findsOneWidget,
    );
    const rigKey = Key('c01-character-modular-rig');
    for (var attempt = 0; attempt < 20; attempt++) {
      if (find.byKey(rigKey).evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    expect(find.byKey(rigKey), findsOneWidget);
    expect(find.byKey(const Key('c01-bone-torso')), findsOneWidget);
    expect(find.byKey(const Key('c01-bone-head')), findsOneWidget);
  });

  testWidgets('preserves existing appearance fields and renders English copy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CharacterSelectionScreen(
          initialAppearance: const {'characterId': 'plant_lover', 'hat': 'cap'},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();
    expect(selectedAppearance, {'characterId': 'mvp_grower', 'hat': 'cap'});
    expect(find.text('Your character'), findsOneWidget);
  });

  testWidgets('animates the C01 preview while character selection is open', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: C01CharacterSprite(idleAnimation: true)),
        ),
      ),
    );

    await tester.pump();
    final animation = find.byKey(const Key('c01-character-idle-animation'));
    expect(animation, findsOneWidget);
    final before = tester.widget<Transform>(animation).transform;

    await tester.pump(const Duration(milliseconds: 500));
    final after = tester.widget<Transform>(animation).transform;

    expect(after, isNot(equals(before)));
  });

  testWidgets('opens the rig editor inline with the requested controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CharacterSelectionScreen(
          initialAppearance: const {},
          onComplete: (_) {},
        ),
      ),
    );

    expect(find.byKey(const Key('c01-editor-mode-toggle')), findsNothing);
    await tester.tap(find.byKey(const Key('open-c01-rig-editor')));
    await tester.pump();
    for (var attempt = 0; attempt < 40; attempt++) {
      if (find.byKey(const Key('c01-editor-exit')).evaluate().isNotEmpty) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(
      find.byKey(const Key('character-selection-game-screen')),
      findsNothing,
    );
    expect(find.byKey(const Key('open-c01-rig-editor')), findsNothing);
    expect(find.text('GROWCRAFTER  /  ACADEMY'), findsNothing);
    expect(find.text('GROWCRAFTER ACADEMY'), findsNothing);
    expect(find.text('GROW. LEARN. BUILD YOUR LEGACY.'), findsNothing);
    expect(find.byKey(const Key('c01-editor-exit')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-run')), findsOneWidget);
    expect(
      find.byKey(const Key('c01-editor-animation-toggle')),
      findsOneWidget,
    );
    final editorStage = find.byKey(const Key('c01-editor-character-stage'));
    expect(tester.getSize(editorStage), const Size(390, 844));
    final controlPanel = find.byKey(const Key('c01-editor-control-panel'));
    final runButton = find.byKey(const Key('c01-editor-run'));
    expect(
      tester.getTopRight(controlPanel).dx,
      closeTo(tester.view.physicalSize.width - 6, 0.1),
    );
    expect(tester.getSize(runButton).width, lessThanOrEqualTo(180));
    expect(
      tester.getSize(find.byKey(const Key('c01-editor-zoom'))).width,
      lessThanOrEqualTo(160),
    );
    expect(find.byKey(const Key('c01-editor-idle')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-jump')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-zoom')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-layer-selection')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-selected-part')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-export')), findsOneWidget);
    expect(
      find.byKey(const Key('c01-editor-calibration-grid')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('c01-editor-nudge-up')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-nudge-down')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-nudge-left')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-nudge-right')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-offset-readout')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-view-selection')), findsOneWidget);
    expect(tester.getSize(controlPanel).width, greaterThan(108));
    expect(tester.getTopLeft(controlPanel).dy, 6);
    expect(tester.getBottomRight(controlPanel).dy, 838);
    final offsetBefore = tester
        .widget<Text>(find.byKey(const Key('c01-editor-offset-readout')))
        .data;
    await tester.tap(find.byKey(const Key('c01-editor-nudge-right')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('c01-editor-offset-readout')))
          .data,
      isNot(offsetBefore),
    );
    expect(
      tester.widget<Slider>(find.byKey(const Key('c01-editor-zoom'))).max,
      3.5,
    );
    await tester.tap(find.byKey(const Key('c01-editor-view-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seite').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('c01-editor-offset-readout')))
          .data,
      'Δ 0 / 0 px',
    );
    await tester.tap(find.byKey(const Key('c01-editor-nudge-left')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('c01-editor-view-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vorne').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('c01-editor-offset-readout')))
          .data,
      'Δ 1 / 0 px',
    );
    await tester.tap(find.byKey(const Key('c01-editor-view-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hinten').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('c01-editor-offset-readout')))
          .data,
      'Δ 0 / 0 px',
    );
    expect(tester.getSize(runButton).height, lessThanOrEqualTo(30));
    expect(
      tester.getSize(find.byKey(const Key('c01-editor-nudge-up'))).width,
      lessThanOrEqualTo(26),
    );
    await tester.tap(find.byKey(const Key('c01-editor-animation-toggle')));
    await tester.pump();
    expect(find.text('Animation AUS'), findsOneWidget);
    await tester.tap(find.byKey(const Key('c01-editor-run')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Animation AUS'), findsOneWidget);
    await tester.tap(find.byKey(const Key('c01-editor-animation-toggle')));
    await tester.pump();
    expect(find.text('Animation AN'), findsOneWidget);
    expect(find.byKey(const Key('c01-character-idle-animation')), findsNothing);

    await tester.tap(find.byKey(const Key('c01-editor-exit')));
    await tester.pump();
    expect(find.byKey(const Key('c01-editor-run')), findsNothing);
    expect(
      find.byKey(const Key('character-selection-continue')),
      findsOneWidget,
    );
  });
}
