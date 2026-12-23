import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets(
    'C01 editor takes the full screen and keeps controls on the right',
    (tester) async {
      tester.view.physicalSize = const Size(900, 700);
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

      await tester.tap(find.byKey(const Key('open-c01-rig-editor')));
      await tester.pump();

      for (var attempt = 0; attempt < 40; attempt++) {
        if (find
            .byKey(const Key('c01-character-modular-rig'))
            .evaluate()
            .isNotEmpty) {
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
      expect(find.text('GROWCRAFTER  /  ACADEMY'), findsNothing);
      expect(
        find.byKey(const Key('c01-editor-character-stage')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('c01-editor-calibration-grid')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('c01-character-modular-rig')),
        findsOneWidget,
      );

      const boneIds = [
        'pelvis',
        'leg_back_thigh',
        'leg_back_shin',
        'leg_back_shoe',
        'leg_front_thigh',
        'leg_front_shin',
        'leg_front_shoe',
        'torso',
        'arm_back_upper',
        'arm_back_forearm',
        'arm_back_hand',
        'head',
        'face_eyes',
        'face_mouth',
        'arm_front_upper',
        'arm_front_forearm',
        'arm_front_hand',
      ];

      for (final id in boneIds) {
        expect(
          find.byKey(Key('c01-bone-$id')),
          findsOneWidget,
          reason: 'Missing character body part: $id',
        );
      }

      expect(find.byKey(const Key('c01-editor-control-panel')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-run')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-idle')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-jump')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-zoom')), findsOneWidget);
      expect(
        find.byKey(const Key('c01-editor-layer-selection')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('c01-editor-layer-correction')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('c01-editor-current-layer')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-selected-part')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-export')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-nudge-up')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-nudge-down')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-nudge-left')), findsOneWidget);
      expect(find.byKey(const Key('c01-editor-nudge-right')), findsOneWidget);

      final stageRect = tester.getRect(
        find.byKey(const Key('c01-editor-character-stage')),
      );
      final panelRect = tester.getRect(
        find.byKey(const Key('c01-editor-control-panel')),
      );
      expect(stageRect.width, 900);
      expect(stageRect.height, 700);
      expect(panelRect.left, greaterThan(stageRect.center.dx));
      expect(panelRect.right, lessThanOrEqualTo(stageRect.right));
      expect(panelRect.height, 688);
      expect(panelRect.width, 176);
      final runRect = tester.getRect(find.byKey(const Key('c01-editor-run')));
      expect(runRect.height, lessThanOrEqualTo(22));
      expect(runRect.center.dx, greaterThan(stageRect.center.dx));

      await tester.tap(find.byKey(const Key('c01-editor-nudge-right')));
      await tester.pump();
      expect(find.textContaining('Δ 1 / 0 px'), findsOneWidget);

      await tester.tap(find.byKey(const Key('c01-editor-run')));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.byKey(const Key('c01-editor-idle')));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.byKey(const Key('c01-editor-jump')));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
    },
  );
}
