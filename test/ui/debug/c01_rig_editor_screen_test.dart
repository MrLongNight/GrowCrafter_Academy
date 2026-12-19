import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/ui/debug/c01_rig_editor_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('C01 editor uses the character-selection rig and requested controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: C01RigEditorScreen()));

    for (var attempt = 0; attempt < 40; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find
          .byKey(const Key('c01-character-modular-rig'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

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

    expect(find.byKey(const Key('c01-editor-mode-toggle')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-run')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-idle')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-jump')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-zoom')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-layer-selection')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-layer-correction')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-selected-part')), findsOneWidget);
    expect(find.byKey(const Key('c01-editor-export')), findsOneWidget);

    final stageRect = tester.getRect(
      find.byKey(const Key('c01-editor-character-stage')),
    );
    final modeRect = tester.getRect(
      find.byKey(const Key('c01-editor-mode-toggle')),
    );
    expect(stageRect.width, greaterThan(stageRect.height));
    expect(modeRect.left, greaterThanOrEqualTo(stageRect.right - 1));
    expect(find.byKey(const Key('c01-bone-highlight-pelvis')), findsNothing);

    await tester.tap(find.byKey(const Key('c01-editor-mode-toggle')));
    await tester.pump();
    expect(find.text('Editor-Modus aktiv'), findsOneWidget);

    await tester.tap(find.byKey(const Key('c01-editor-run')));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byKey(const Key('c01-editor-idle')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const Key('c01-editor-jump')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
  });
}
