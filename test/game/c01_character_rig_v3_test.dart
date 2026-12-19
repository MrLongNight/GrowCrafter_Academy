import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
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
    expect(C01RigAssembly.flipXFor('arm_back_forearm'), isFalse);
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
    'C01 renderer uses calibrated wrist pivots without mirroring one limb',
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
        findsNothing,
      );
      final handRotation = tester.widget<Transform>(
        find.byKey(const Key('c01-bone-rotation-arm_back_hand')),
      );
      final alignment = handRotation.alignment! as Alignment;
      expect(alignment.x, closeTo(-0.68, 0.001));
      expect(alignment.y, closeTo(-0.8, 0.001));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('C01 rig fits the viewport and exports a visual proof', (
    tester,
  ) async {
    const viewportKey = Key('c01-rig-visual-proof');
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: viewportKey,
            child: SizedBox(
              width: 240,
              height: 480,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _C01PreviewGridPainter()),
                  const C01CharacterRigV3Widget(phase: 0, idle: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _waitForRig(tester);
    // Load every sprite through the real asset/image pipeline before asking
    // the engine for a rasterized RepaintBoundary. Fake time alone does not
    // advance asynchronous image decoding in widget tests.
    final imageWidgets = tester.widgetList<Image>(find.byType(Image)).toList();
    await tester.runAsync(() async {
      await Future.wait(
        imageWidgets.map((imageWidget) {
          final context = tester.element(find.byWidget(imageWidget));
          return precacheImage(imageWidget.image, context);
        }),
      );
    });
    await tester.pump();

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
    final viewportRect = tester.getRect(find.byKey(viewportKey));
    for (final boneId in boneIds) {
      final rect = tester.getRect(find.byKey(Key('c01-bone-$boneId')));
      expect(
        rect.left - viewportRect.left,
        greaterThanOrEqualTo(-0.5),
        reason: boneId,
      );
      expect(
        rect.top - viewportRect.top,
        greaterThanOrEqualTo(-0.5),
        reason: boneId,
      );
      expect(
        rect.right - viewportRect.left,
        lessThanOrEqualTo(240.5),
        reason: boneId,
      );
      expect(
        rect.bottom - viewportRect.top,
        lessThanOrEqualTo(480.5),
        reason: boneId,
      );
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(viewportKey),
    );
    await tester.runAsync(() async {
      final rendered = await boundary.toImage(pixelRatio: 2);
      try {
        final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
        final output = File('build/c01-character-preview.png');
        await output.parent.create(recursive: true);
        await output.writeAsBytes(png!.buffer.asUint8List());
      } finally {
        rendered.dispose();
      }
    });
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

class _C01PreviewGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF7F8FA),
    );

    for (var x = 0.0; x <= size.width; x += 20) {
      final major = x % 100 == 0;
      final paint = Paint()
        ..color = major ? const Color(0xFFB8C2CC) : const Color(0xFFE0E5EA)
        ..strokeWidth = major ? 1.2 : 0.6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (var y = 0.0; y <= size.height; y += 20) {
      final major = y % 100 == 0;
      final paint = Paint()
        ..color = major ? const Color(0xFFB8C2CC) : const Color(0xFFE0E5EA)
        ..strokeWidth = major ? 1.2 : 0.6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
