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

  void expectViolation(String expected) {
    expect(checkProject(project).join('\n'), contains(expected));
  }

  test('blocks package exports and parts', () async {
    await writeFile(
      'lib/core/blocked.dart',
      "import 'package:flutter/widgets.dart';\n"
      "export 'package:growcrafter_academy/ui/private.dart';\n"
      "part 'package:growcrafter_academy/ui/private.dart';\n",
    );

    expectViolation(
      'forbidden Core directive "package:flutter/widgets.dart"',
    );
    expectViolation(
      'forbidden Core directive "package:growcrafter_academy/ui/private.dart"',
    );
  });

  test('allows approved Core directives', () async {
    await writeFile(
      'lib/core/allowed.dart',
      "import 'dart:async';\n"
      "import 'package:meta/meta.dart';\n"
      "import 'package:collection/collection.dart';\n"
      "import 'package:growcrafter_academy/core/time.dart';\n"
      "export '../shared.dart';\n"
      "part 'allowed_part.dart';\n",
    );

    expect(checkProject(project), isEmpty);
  });

  test('blocks dart:html and dart:ui', () async {
    await writeFile(
      'lib/core/blocked.dart',
      "import 'dart:html';\n"
      "export 'dart:ui';\n",
    );

    expectViolation('forbidden Core directive "dart:html"');
    expectViolation('forbidden Core directive "dart:ui"');
  });

  test('checks nested PNG names and exempts source', () async {
    await writeFile('assets/nested/icon.png', 'bad');
    await writeFile('assets/nested/shop_item_lampe_led.png', 'good');
    await writeFile('assets/source/icon.png', 'source');

    final violations = checkProject(project).join('\n');

    expect(violations, contains('assets/nested/icon.png'));
    expect(
      violations,
      isNot(contains('assets/nested/shop_item_lampe_led.png')),
    );
    expect(violations, isNot(contains('assets/source/icon.png')));
  });

  test('blocks dart:math Random and Random.secure', () async {
    await writeFile(
      'lib/core/random/prefixed.dart',
      "import 'dart:math' as math;\n"
      'final secure = math.Random.secure();\n'
      'final math.Random? typed;\n',
    );
    await writeFile(
      'lib/core/random/unprefixed.dart',
      "import 'dart:math';\n"
      'final Random? typed;\n',
    );

    final violations = checkProject(project)
        .where((violation) => violation.contains('Random and Random.secure()'))
        .toList();

    expect(violations, hasLength(2));
  });

  test('blocks source and test PNG asset declarations', () async {
    await writeFile('assets/source/source.png', 'source');
    await writeFile('assets/sprites/sample_item_test.png', 'test');
    await writeFile(
      'pubspec.yaml',
      'flutter:\n'
      '  assets:\n'
      '    - assets/source/\n'
      '    - assets/sprites/\n',
    );

    expectViolation(
      'assets/source/ must not be declared under flutter.assets',
    );
    expectViolation('*_test.png must not be declared under flutter.assets');
  });
}
