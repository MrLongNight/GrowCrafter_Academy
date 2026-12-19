import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/ui/debug/c01_rig_editor_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Prevents regressions to an empty canvas or placeholder-only rig.
void main() {
  testWidgets('emergency editor renders the complete character-selection rig', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: C01RigEditorScreen()),
    );

    for (var attempt = 0; attempt < 30; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find
          .byKey(const Key('c01-character-modular-rig'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('c01-rig-editor-stage')), findsOneWidget);
    expect(find.byKey(const Key('c01-rig-editor-preview')), findsOneWidget);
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
      final bone = find.byKey(Key('c01-bone-$id'));
      expect(bone, findsOneWidget, reason: 'Missing visible rig layer: $id');
      expect(
        tester.getSize(bone).shortestSide,
        greaterThan(0),
        reason: 'Rig layer has no render size: $id',
      );
    }

    expect(tester.takeException(), isNull);
  });
}
