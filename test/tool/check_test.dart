import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('growacademy-check-');
    _createProjectFolders(root);
    File('${root.path}/tool/forbidden_words.txt').writeAsStringSync('banned\n');
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  test('detects restricted imports in core', () {
    _write(root, 'lib/core/sample.dart', "import 'dart:io';\n");
    expect(_checkCodes(root), contains('core_import'));
  });

  test('detects forbidden identifiers and asset ids', () {
    _write(root, 'lib/core/model.dart', 'class BannedType {}\n');
    _write(root, 'assets/manifest.json', '[{"id":"bannedAsset"}]');
    expect(_checkCodes(root), contains('forbidden_word'));
  });

  test('detects visible string literals in text widgets', () {
    _write(root, 'lib/ui/sample.dart', "Text('Visible label');\n");
    expect(_checkCodes(root), contains('hardcoded_string'));
  });

  test('allows visible strings with an explicit l10n ignore reason', () {
    _write(
      root,
      'lib/ui/sample.dart',
      "// l10n-ignore: test fixture\nText('Visible label');\n",
    );
    expect(_checkCodes(root), isNot(contains('hardcoded_string')));
  });

  test('detects keys missing from the English ARB file', () {
    _write(root, 'lib/l10n/app_de.arb', '{"home_title":"Start"}');
    _write(root, 'lib/l10n/app_en.arb', '{"other_title":"Home"}');
    expect(_checkCodes(root), contains('arb_keys'));
  });

  test('detects asset names outside the required convention', () {
    _write(root, 'assets/images/wrong.png', 'placeholder');
    expect(_checkCodes(root), contains('asset_name'));
  });

  test('detects Random calls in core but ignores comments and strings', () {
    _write(
      root,
      'lib/core/sample.dart',
      "final text = 'Random()';\n// Random()\nfinal value = Random();\n",
    );
    expect(_checkCodes(root), contains('core_random'));
  });
}

Set<String> _checkCodes(Directory root) =>
    checkProject(root).map((issue) => issue.code).toSet();

void _createProjectFolders(Directory root) {
  for (final path in [
    'tool',
    'lib/core',
    'lib/ui',
    'lib/game',
    'lib/l10n',
    'assets/images',
  ]) {
    Directory('${root.path}/$path').createSync(recursive: true);
  }
}

void _write(Directory root, String path, String contents) {
  File('${root.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(contents);
}
