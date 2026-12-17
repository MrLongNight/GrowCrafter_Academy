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
      'sell*\nvend*\ndeal*\ntrade\ntraffic*\nprice per gram\n'
      'dispensary\norder weed\ndelivery\nsmoke\nhigh\nstoner\n'
      '420\nblunt\nbong\nGras kaufen\n',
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
      "import 'dart:io';\nclass Clock {}\n",
    );

    final violations = checkProject(project);

    expect(
      violations.join('\n'),
      contains('forbidden Core directive "dart:io"'),
    );
  });

  test('rejects prohibited identifiers and asset IDs', () async {
    await writeFile('lib/core/economy/seller.dart', 'const sellerCount = 1;\n');
    await writeFile(
      'game_assets/runtime/data/catalog.json',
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

  test('rejects non-WebP runtime image assets', () async {
    await writeFile('game_assets/runtime/images/scene.png', 'placeholder');

    final violations = checkProject(project);

    expect(
      violations.join('\n'),
      contains('runtime images must be .webp and runtime audio must be .ogg'),
    );
  });

  test('accepts canonical WebP and OGG runtime media', () async {
    await writeFile('game_assets/runtime/sprites/pot_ingame.webp', 'webp');
    await writeFile('game_assets/runtime/scenes/cleanplate_full.webp', 'webp');
    await writeFile(
      'game_assets/runtime/audio/sfx/door_close_oneshot.ogg',
      'ogg',
    );
    expect(checkProject(project), isEmpty);
  });

  test('rejects Random() in Core', () async {
    await writeFile('lib/core/sim/growth.dart', 'final random = Random();\n');

    final violations = checkProject(project);

    expect(
      violations.join('\n'),
      contains('Random and Random.secure() are forbidden in Core'),
    );
  });
}
