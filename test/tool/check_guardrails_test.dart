import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart';

void main() {
  late Directory project;

  setUp(() async {
    project = await Directory.systemTemp.createTemp('guardrails_test_');
    final words = File('${project.path}/tool/forbidden_words.txt');
    await words.parent.create(recursive: true);
    await words.writeAsString('sell*\ndeal*\ntrade\n');
  });

  tearDown(() async {
    await project.delete(recursive: true);
  });

  Future<void> writeFile(String path, String content) async {
    final file = File('${project.path}/$path');
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  Future<void> writeLines(String path, List<String> lines) {
    return writeFile(path, lines.join('\n'));
  }

  void expectViolation(String expected) {
    expect(checkProject(project).join('\n'), contains(expected));
  }

  test('does not treat numeric JSON values as forbidden identifiers', () async {
    await writeFile(
      'game_assets/runtime/data/catalog.json',
      '{"watts": 420, "xp_reward": 420, "name": "WhisperEC 420"}',
    );
    final violations = checkProject(project).join('\n');
    expect(violations, isEmpty);
  });

  test('blocks package imports', () async {
    await writeFile(
      'lib/core/i.dart',
      "import 'package:flutter/widgets.dart';",
    );
    expectViolation('forbidden Core directive "package:flutter/widgets.dart"');
  });

  test('blocks package exports and parts', () async {
    const uri = 'package:growcrafter_academy/ui/x.dart';
    await writeFile('lib/core/e.dart', "export '$uri';");
    await writeFile('lib/core/p.dart', "part '$uri';");
    expectViolation('forbidden Core directive "$uri"');
  });

  test('allows approved Core directives', () async {
    await writeFile('lib/core/d.dart', "import 'dart:async';");
    await writeFile('lib/core/m.dart', "import 'package:meta/meta.dart';");
    await writeFile(
      'lib/core/c.dart',
      "import 'package:collection/collection.dart';",
    );
    const uri = 'package:growcrafter_academy/core/time.dart';
    await writeFile('lib/core/g.dart', "import '$uri';");
    await writeFile('lib/core/r.dart', "export '../shared.dart';");
    await writeFile('lib/core/p.dart', "part 'allowed_part.dart';");

    expect(checkProject(project), isEmpty);
  });

  test('blocks dart:html and dart:ui', () async {
    await writeFile('lib/core/h.dart', "import 'dart:html';");
    await writeFile('lib/core/u.dart', "export 'dart:ui';");
    expectViolation('forbidden Core directive "dart:html"');
    expectViolation('forbidden Core directive "dart:ui"');
  });

  test('checks nested WebP names and exempts source', () async {
    await writeFile('game_assets/runtime/nested/icon-bad.webp', 'bad');
    await writeFile(
      'game_assets/runtime/nested/shop_item_lampe_led.webp',
      'good',
    );
    await writeFile('game_assets/runtime/source/icon.png', 'source');
    final violations = checkProject(project).join('\n');
    expect(violations, contains('game_assets/runtime/nested/icon-bad.webp'));
    expect(
      violations,
      isNot(contains('game_assets/runtime/nested/shop_item_lampe_led.webp')),
    );
    expect(violations, isNot(contains('game_assets/runtime/source/icon.png')));
    expect(
      violations,
      contains('runtime media must use lowercase ASCII snake_case'),
    );
  });

  test('allows canonical C01 character sprite asset names', () async {
    await writeFile(
      'game_assets/runtime/sprites/characters/C01_character-male/c01_character-male_body_01_trans.webp',
      'approved',
    );
    expect(checkProject(project), isEmpty);
  });

  test('blocks dart:math Random and Random.secure', () async {
    await writeLines('lib/core/r1.dart', [
      "import 'dart:math' as math;",
      'final secure = math.Random.secure();',
      'final math.Random? typed;',
    ]);
    await writeLines('lib/core/r2.dart', [
      "import 'dart:math';",
      'final Random? typed;',
    ]);
    final violations = checkProject(project)
        .where((v) => v.contains('Random and Random.secure()'))
        .toList();
    expect(violations, hasLength(2));
  });

  test('blocks source and test PNG asset declarations', () async {
    await writeFile('game_assets/runtime/source/source.png', 'source');
    await writeFile('game_assets/runtime/sprites/sample_item_test.png', 'test');
    await writeLines('pubspec.yaml', [
      'flutter:',
      '  assets:',
      '    - game_assets/runtime/source/',
      '    - game_assets/runtime/sprites/',
    ]);
    expectViolation(
      'game_assets/runtime/source/ must not be declared under flutter.assets',
    );
    expectViolation('*_test.png must not be declared under flutter.assets');
  });
}
