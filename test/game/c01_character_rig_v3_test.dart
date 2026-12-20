import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:growcrafter_academy/game/c01_character_rig_v3_widget.dart';
import 'package:growcrafter_academy/game/c01_rig_geometry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('C01 v3 rig config declares every bone sprite', () async {
    final raw = await rootBundle.loadString(
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json',
    );
    final config = jsonDecode(raw) as Map<String, dynamic>;
    final sprites = config['sprites'] as Map<String, dynamic>;
    final skeleton = config['skeleton'] as Map<String, dynamic>;
    final bones = skeleton['bones_topological_order'] as List<dynamic>;

    expect(config['schema_version'], '3.0.0');
    expect(sprites, hasLength(81));
    expect(bones, hasLength(17));
    for (final item in bones) {
      final bone = item as Map<String, dynamic>;
      expect(
        sprites.containsKey(bone['sprite']),
        isTrue,
        reason: 'Missing sprite for bone ${bone['id']}',
      );
    }

    for (final entry in sprites.entries) {
      final metadata = entry.value as Map<String, dynamic>;
      final file = metadata['file'] as String;
      await rootBundle.load(
        'game_assets/C01_character-male_import_package/sprites/$file',
      );
    }
  });

  test('C01 runtime assembly keeps far limbs behind and fixes joint order', () {
    expect(C01RigAssembly.zIndexFor('arm_back_upper', 15), 15);
    expect(C01RigAssembly.zIndexFor('arm_back_forearm', 16), 16);
    expect(C01RigAssembly.zIndexFor('leg_back_thigh', 12), 12);
    expect(C01RigAssembly.zIndexFor('leg_back_shin', 11), 11);
    expect(C01RigAssembly.zIndexFor('leg_back_shoe', 10), 10);
    expect(C01RigAssembly.flipXFor('arm_back_forearm'), isTrue);
    expect(C01RigAssembly.mouthHorizontalNudge, 0.04);
  });

  test('C01 right/far arm stays on the far shoulder side', () async {
    final raw = await rootBundle.loadString(
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json',
    );
    final config = jsonDecode(raw) as Map<String, dynamic>;
    final bones =
        (config['skeleton'] as Map<String, dynamic>)['bones_topological_order']
            as List<dynamic>;
    final byId = {
      for (final item in bones)
        (item as Map<String, dynamic>)['id'] as String: item,
    };
    final backUpper = byId['arm_back_upper'] as Map<String, dynamic>;
    final backForearm = byId['arm_back_forearm'] as Map<String, dynamic>;
    final frontUpper = byId['arm_front_upper'] as Map<String, dynamic>;

    expect(backUpper['parent'], 'torso');
    expect(backUpper['attach_on_parent'][0], greaterThan(0.5));
    expect(backForearm['parent'], 'arm_back_upper');
    expect(frontUpper['attach_on_parent'][0], lessThan(0.5));
    expect(
      C01RigAssembly.zIndexFor('arm_back_upper', 999),
      lessThan(C01RigAssembly.zIndexFor('torso', -999)),
    );
    expect(
      C01RigAssembly.zIndexFor('arm_back_forearm', 999),
      lessThan(C01RigAssembly.zIndexFor('torso', -999)),
    );
  });

  testWidgets(
    'C01 renderer mirrors the calibrated far-side limb and wrist pivot',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 240,
            height: 480,
            child: const C01CharacterRigV3Widget(phase: 0, idle: true),
          ),
        ),
      );
      await _waitForRig(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.byKey(const Key('c01-bone-flip-arm_back_forearm')),
        findsOneWidget,
      );
      final handRotation = tester.widget<Transform>(
        find.byKey(const Key('c01-bone-rotation-arm_back_hand')),
      );
      final alignment = handRotation.alignment! as Alignment;
      expect(alignment.x, closeTo(0.68, 0.001));
      expect(alignment.y, closeTo(-0.8, 0.001));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('C01 renderer uses the selected front, side and back views', (
    tester,
  ) async {
    Future<String> renderHead(String viewMode) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 240,
            height: 480,
            child: C01CharacterRigV3Widget(
              phase: 0,
              idle: true,
              viewMode: viewMode,
            ),
          ),
        ),
      );
      await _waitForRig(tester);
      final headImage = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const Key('c01-bone-head')),
          matching: find.byType(Image),
        ),
      );
      return (headImage.image as AssetImage).assetName;
    }

    expect(
      await renderHead('front_portrait'),
      endsWith('/head_front_blank.png'),
    );
    expect(
      await renderHead('side_profile'),
      endsWith('/head_side_blank.png'),
    );
    expect(await renderHead('back'), endsWith('/head_back.png'));
    expect(find.byKey(const Key('c01-bone-face_eyes')), findsNothing);
    expect(find.byKey(const Key('c01-bone-face_mouth')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor bone nudges do not rescale the character', (
    tester,
  ) async {
    Future<double> torsoWidth(Map<String, Offset> offsets) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 240,
            height: 480,
            child: C01CharacterRigV3Widget(
              phase: 0,
              idle: false,
              editorMode: true,
              viewMode: 'front_portrait',
              editorOffsets: offsets,
            ),
          ),
        ),
      );
      await _waitForRig(tester);
      return tester
          .widget<Positioned>(find.byKey(const Key('c01-bone-torso')))
          .width!;
    }

    final baseWidth = await torsoWidth(const {});
    final movedWidth = await torsoWidth(const {
      'arm_front_hand': Offset(180, 0),
    });
    expect(movedWidth, closeTo(baseWidth, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 v3 renderer loads the calibrated sprite layers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 240,
            height: 480,
            child: const C01CharacterRigV3Widget(phase: 0, idle: true),
          ),
        ),
      ),
    );
    await _waitForRig(tester);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _waitForRig(WidgetTester tester) async {
  const rigKey = Key('c01-character-modular-rig');
  for (var attempt = 0; attempt < 20; attempt++) {
    if (find.byKey(rigKey).evaluate().isNotEmpty) return;
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
  }
}
