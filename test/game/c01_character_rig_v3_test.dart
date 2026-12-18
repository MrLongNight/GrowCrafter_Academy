import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:growcrafter_academy/game/c01_character_rig_v3_widget.dart';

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
    final bones =
        skeleton['bones_topological_order'] as List<dynamic>;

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

  testWidgets('C01 v3 renderer loads the calibrated sprite layers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 240,
          height: 480,
          child: const C01CharacterRigV3Widget(
            phase: 0,
            idle: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
