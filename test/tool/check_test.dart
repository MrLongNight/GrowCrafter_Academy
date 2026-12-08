import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart';

void main() {
  late Directory project;

  setUp(() async {
    project = await Directory.systemTemp.createTemp('growcrafter_check_');
    final words = File('${project.path}/tool/forbidden_words.txt');
    await words.parent.create(recursive: true);
    await words.writeAsString(
      'sell*\\nvend*\\ndeal*\\ntrade\\ntraffic*\\nprice per gram\\n'
      'dispensary\\norder weed\\ndelivery\\nsmoke\\nhigh\\nstoner\\n'
      '420\\nblunt\\nbong\\nGras kaufen\\n',
    );
  });

  tearDown(() async {
    await project.delete(recursive: true);
  });

  Future<void> writeFile(String relativePath, String content) async {
    final file = File('${project.path}/$relativePath');
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  test('passes when the project has no violations', () {
    expect(checkProject(project), isEmpty);
  });

  test('rejects Flutter and dart:io imports in Core', () async {
    await writeFile(
      'lib/core/time/clock.dart',
      "import 'dart:io';\\nclass Clock {}\\n",
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(contains('forbidden Core directive "dart:io"')),
    );
  });

  test('rejects prohibited identifiers and asset IDs', () async {
    await writeFile(
      'lib/core/economy/seller.dart',
      'const sellerCount = 1;\\n',
    );
    await writeFile(
      'assets/data/catalog.json',
      '{"items":[{"id":"dealFlow"}]}',
    );

    final violations = checkProject(project);

    expect(violations, contains(contains('forbidden path token "seller"')));
    expect(
      violations,
      contains(contains('forbidden identifier "sellerCount"')),
    );
    expect(violations, contains(contains('forbidden identifier "dealFlow"')));
  });

  test(
    'rejects hardcoded Text literals but accepts justified exceptions',
    () async {
      await writeFile('lib/ui/home_screen.dart', """
Widget build() => const Text('Hardcoded title');
// l10n-ignore: static developer-only preview
Widget preview() => const Text('Preview');
""");

      final violations = checkProject(project);

      expect(violations, hasLength(1));
      expect(violations.single, contains('hardcoded Text literal'));
    },
  );

  test('rejects missing ARB keys between German and English', () async {
    await writeFile(
      'lib/l10n/app_de.arb',
      '{"@@locale":"de","homeTitle":"Startseite",'
      '"settingsTitle":"Einstellungen"}',
    );
    await writeFile(
      'lib/l10n/app_en.arb',
      '{"@@locale":"en","homeTitle":"Home"}',
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(contains('app_en.arb: missing key "settingsTitle"')),
    );
  });

  test('rejects PNG assets outside the required naming schema', () async {
    await writeFile('assets/images/scene.png', 'placeholder');

    final violations = checkProject(project);

    expect(
      violations,
      contains(
        contains('PNG asset must use at least three snake_case components'),
      ),
    );
  });

  test('rejects Random() in Core', () async {
    await writeFile(
      'lib/core/sim/growth.dart',
      'final random = Random();\\n',
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(
        contains('Random and Random.secure() are forbidden in Core'),
      ),
    );
  });

  test(
    'rejects disallowed package imports, exports, and parts in Core',
    () async {
      await writeFile(
        'lib/core/time/clock.dart',
        "export 'package:flutter/widgets.dart';\\n"
        "part 'package:growcrafter_academy/ui/private.dart';\\n",
      );

      final violations = checkProject(project);

      expect(
        violations,
        contains(
          contains('forbidden Core directive "package:flutter/widgets.dart"'),
        ),
      );
      expect(
        violations,
        contains(
          contains(
            'forbidden Core directive '
            '"package:growcrafter_academy/ui/private.dart"',
          ),
        ),
      );
    },
  );

  test(
    'allows approved Core package imports and relative directives',
    () async {
      await writeFile(
        'lib/core/time/clock.dart',
        "import 'dart:async';\\n"
        "import 'package:meta/meta.dart';\\n"
        "import 'package:collection/collection.dart';\\n"
        "import 'package:growcrafter_academy/core/time/sim_time.dart';\\n"
        "export '../shared.dart';\\n"
        "part 'clock_part.dart';\\n",
      );

      expect(checkProject(project), isEmpty);
    },
  );

  test('rejects dart:html directives in Core', () async {
    await writeFile(
      'lib/core/time/clock.dart',
      "import 'dart:html';\\n",
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(contains('forbidden Core directive "dart:html"')),
    );
  });

  test('checks PNG naming recursively outside assets/source', () async {
    await writeFile('assets/sprites/nested/icon.png', 'placeholder');
    await writeFile(
      'assets/sprites/shop_item_lampe_led.png',
      'valid name',
    );
    await writeFile(
      'assets/source/generated/icon.png',
      'source files are exempt',
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(contains('assets/sprites/nested/icon.png')),
    );
    expect(
      violations,
      isNot(contains(contains('assets/sprites/shop_item_lampe_led.png'))),
    );
    expect(
      violations,
      isNot(contains(contains('assets/source/generated/icon.png'))),
    );
  });

  test('rejects Random.secure and dart:math Random in Core', () async {
    await writeFile(
      'lib/core/random/secure_rng.dart',
      "import 'dart:math' as math;\\n"
      'final secure = math.Random.secure();\\n'
      'final math.Random? typedRandom;\\n',
    );
    await writeFile(
      'lib/core/random/unseeded_rng.dart',
      "import 'dart:math';\\n"
      'final random = Random();\\n',
    );

    final violations = checkProject(project);

    expect(
      violations.where(
        (violation) => violation.contains(
          'Random and Random.secure() are forbidden in Core',
        ),
      ),
      hasLength(2),
    );
  });

  test('rejects source and test PNGs declared in Flutter assets', () async {
    await writeFile(
      'assets/source/generated/test_image.png',
      'source file',
    );
    await writeFile(
      'assets/sprites/equipment/test_image_test.png',
      'test file',
    );
    await writeFile(
      'pubspec.yaml',
      'flutter:\\n'
      '  assets:\\n'
      '    - assets/source/\\n'
      '    - assets/sprites/\\n',
    );

    final violations = checkProject(project);

    expect(
      violations,
      contains(
        contains(
          'assets/source/ must not be declared under flutter.assets',
        ),
      ),
    );
    expect(
      violations,
      contains(
        contains('*_test.png must not be declared under flutter.assets'),
      ),
    );
  });
}
