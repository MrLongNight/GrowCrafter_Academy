import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('inline C01 editor renders all rig parts and requested controls', (
    tester,
  ) async {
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
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('c01-character-modular-rig')).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('character-selection-game-screen')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-character-stage')), findsOneWidget);
    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);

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
        reason: 'Missing character-selection body part: $id',
      );
    }

    expect(find.byKey(const Key('c01-editor-run')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-idle')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-jump')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-zoom')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-layer-selection')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-layer-correction')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-current-layer')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-selected-part')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-export')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
