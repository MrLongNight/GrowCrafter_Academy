import 'dart:convert';
import 'dart:io';

final RegExp _tokenPattern = RegExp('[A-Za-z0-9_]+');
final RegExp _directivePattern = RegExp(
  r'''\b(import|export|part)\s+(?:of\s+)?['"]([^'"]+)['"]''',
);
final RegExp _mathImportPattern = RegExp(
  r'''\bimport\s+['"]dart:math['"](?:\s+as\s+([A-Za-z_$][\w$]*))?''',
);
final RegExp _randomPattern = RegExp(r'\bRandom\s*(?:\.\s*secure\s*)?\(');
final RegExp _textLiteralPattern = RegExp(
  r'''\bText\s*\(\s*(['"])(.*?)\1''',
  multiLine: true,
);
final RegExp _assetNamePattern = RegExp(
  r'^[a-z0-9]+(_[a-z0-9]+){2,}\.png,
);

/// Checks architecture, localization, asset, and wording rules.
List<String> checkProject(Directory root, {List<String>? forbiddenWords}) {
  final violations = <String>[];
  final words = forbiddenWords ?? _loadForbiddenWords(root, violations);

  _checkCoreImports(root, violations);
  _checkForbiddenIdentifiers(root, words, violations);
  _checkHardcodedUiStrings(root, violations);
  _checkLocalizationParity(root, violations);
  _checkAssetNames(root, violations);
  _checkDeclaredAssets(root, violations);
  _checkRandomUsage(root, violations);

  violations.sort();
  return violations;
}

void main() {
  final violations = checkProject(Directory.current);
  if (violations.isEmpty) {
    stdout.writeln('Guardrail check passed.');
    return;
  }

  stderr.writeln('Guardrail check failed: ${violations.length} violation(s).');
  for (final violation in violations) {
    stderr.writeln('- $violation');
  }
  exitCode = 1;
}

List<String> _loadForbiddenWords(Directory root, List<String> violations) {
  final file = File(_join(root, 'tool/forbidden_words.txt'));
  if (!file.existsSync()) {
    violations.add('tool/forbidden_words.txt: forbidden-word list is missing');
    return const [];
  }

  return file
      .readAsLinesSync()
      .map((line) => line.trim().toLowerCase())
      .where((line) => line.isNotEmpty && !line.startsWith('#'))
      .toList();
}

void _checkCoreImports(Directory root, List<String> violations) {
  final coreDirectory = Directory(_join(root, 'lib/core'));
  for (final file in _filesIn(coreDirectory)) {
    if (!file.path.endsWith('.dart')) {
      continue;
    }

    final relativePath = _relative(root, file);
    final content = file.readAsStringSync();
    for (final match in _directivePattern.allMatches(content)) {
      final uri = match.group(2);
      if (uri == null || _isAllowedCoreDirective(uri)) {
        continue;
      }

      violations.add(
        '$relativePath: forbidden Core directive "$uri"',
      );
    }
  }
}

bool _isAllowedCoreDirective(String uri) {
  if (uri.startsWith('dart:')) {
    return !const {'dart:io', 'dart:ui', 'dart:html'}.contains(uri);
  }
  if (uri.startsWith('.') || (!uri.contains(':') && !uri.startsWith('/'))) {
    return true;
  }
  if (uri.startsWith('package:growcrafter_academy/core/')) {
    return true;
  }
  return uri == 'package:meta' ||
      uri.startsWith('package:meta/') ||
      uri == 'package:collection' ||
      uri.startsWith('package:collection/');
}

void _checkForbiddenIdentifiers(
  Directory root,
  List<String> forbiddenWords,
  List<String> violations,
) {
  final sourceFiles = <File>[
    ..._filesIn(Directory(_join(root, 'lib'))),
    ..._filesIn(Directory(_join(root, 'assets'))),
  ];

  for (final file in sourceFiles) {
    final relativePath = _relative(root, file);
    if (relativePath.endsWith('/.gitkeep')) {
      continue;
    }

    _addForbiddenTokens(
      relativePath,
      relativePath,
      forbiddenWords,
      violations,
      isPath: true,
    );

    final isDartSource =
        relativePath.startsWith('lib/') && relativePath.endsWith('.dart');
    final isAssetData =
        relativePath.startsWith('assets/data/') &&
        relativePath.endsWith('.json');
    final isArb =
        relativePath.startsWith('lib/l10n/') && relativePath.endsWith('.arb');

    if (isDartSource || isAssetData) {
      _addForbiddenTokens(
        relativePath,
        file.readAsStringSync(),
        forbiddenWords,
        violations,
      );
    } else if (isArb) {
      _checkArbIdentifiers(relativePath, file, forbiddenWords, violations);
    }
  }
}

void _checkArbIdentifiers(
  String relativePath,
  File file,
  List<String> forbiddenWords,
  List<String> violations,
) {
  try {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is! Map<String, Object?>) {
      violations.add('$relativePath: ARB root must be a JSON object');
      return;
    }

    for (final key in decoded.keys) {
      if (key.startsWith('@')) {
        continue;
      }
      _addForbiddenTokens(relativePath, key, forbiddenWords, violations);
    }
  } on FormatException {
    violations.add('$relativePath: invalid JSON/ARB file');
  }
}

void _addForbiddenTokens(
  String relativePath,
  String content,
  List<String> forbiddenWords,
  List<String> violations, {
  bool isPath = false,
}) {
  for (final match in _tokenPattern.allMatches(content)) {
    final token = match.group(0);
    if (token != null && _isForbiddenToken(token, forbiddenWords)) {
      violations.add(
        '$relativePath: forbidden '
        '${isPath ? 'path token' : 'identifier'} "$token"',
      );
    }
  }

  for (final word in forbiddenWords.where((entry) => entry.contains(' '))) {
    final pattern = RegExp(
      r'\b' + RegExp.escape(word) + r'\b',
      caseSensitive: false,
    );
    if (pattern.hasMatch(content)) {
      violations.add('$relativePath: forbidden phrase "$word"');
    }
  }
}

bool _isForbiddenToken(String token, List<String> forbiddenWords) {
  final normalized = token.toLowerCase();
  for (final entry in forbiddenWords) {
    if (entry.contains(' ')) {
      continue;
    }
    if (entry.endsWith('*')) {
      if (normalized.startsWith(entry.substring(0, entry.length - 1))) {
        return true;
      }
    } else if (normalized == entry) {
      return true;
    }
  }
  return false;
}

void _checkHardcodedUiStrings(Directory root, List<String> violations) {
  for (final relativeDirectory in ['lib/ui', 'lib/game']) {
    final directory = Directory(_join(root, relativeDirectory));
    for (final file in _filesIn(directory)) {
      if (!file.path.endsWith('.dart')) {
        continue;
      }

      final relativePath = _relative(root, file);
      final content = file.readAsStringSync();
      for (final match in _textLiteralPattern.allMatches(content)) {
        if (!_hasL10nIgnoreBefore(content, match.start)) {
          violations.add(
            '$relativePath: hardcoded Text literal; '
            'use an ARB key or add // l10n-ignore: reason',
          );
        }
      }
    }
  }
}

bool _hasL10nIgnoreBefore(String content, int offset) {
  final currentLineStart = content.lastIndexOf('\n', offset);
  if (currentLineStart < 0) {
    return false;
  }

  final previousLineStart = content.lastIndexOf('\n', currentLineStart - 1) + 1;
  final previousLine = content.substring(previousLineStart, currentLineStart);
  return previousLine.trim().startsWith('// l10n-ignore:') &&
      previousLine.trim().length > '// l10n-ignore:'.length;
}

void _checkLocalizationParity(Directory root, List<String> violations) {
  final german = File(_join(root, 'lib/l10n/app_de.arb'));
  final english = File(_join(root, 'lib/l10n/app_en.arb'));
  if (!german.existsSync() && !english.existsSync()) {
    return;
  }
  if (german.existsSync() != english.existsSync()) {
    violations.add('lib/l10n: app_de.arb and app_en.arb must both exist');
    return;
  }

  try {
    final germanJson = jsonDecode(german.readAsStringSync());
    final englishJson = jsonDecode(english.readAsStringSync());
    if (germanJson is! Map<String, Object?> ||
        englishJson is! Map<String, Object?>) {
      violations.add('lib/l10n: ARB roots must be JSON objects');
      return;
    }

    final germanSet = germanJson.keys
        .where((key) => !key.startsWith('@'))
        .toSet();
    final englishSet = englishJson.keys
        .where((key) => !key.startsWith('@'))
        .toSet();

    for (final key in germanSet.difference(englishSet)) {
      violations.add('lib/l10n/app_en.arb: missing key "$key"');
    }
    for (final key in englishSet.difference(germanSet)) {
      violations.add('lib/l10n/app_de.arb: missing key "$key"');
    }
  } on FormatException {
    violations.add('lib/l10n: invalid JSON/ARB file');
  }
}

void _checkAssetNames(Directory root, List<String> violations) {
  final assetDirectory = Directory(_join(root, 'assets'));
  for (final file in _filesIn(assetDirectory)) {
    final relativePath = _relative(root, file);
    if (relativePath.startsWith('assets/source/')) {
      continue;
    }

    final name = file.uri.pathSegments.isEmpty
        ? file.path
        : file.uri.pathSegments.last;
    if (name.toLowerCase().endsWith('.png') &&
        !_assetNamePattern.hasMatch(name)) {
      violations.add(
        '$relativePath: PNG asset must match '
        '^[a-z0-9]+(_[a-z0-9]+){2,}\\.png$',
      );
    }
  }
}

void _checkDeclaredAssets(Directory root, List<String> violations) {
  final pubspec = File(_join(root, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    return;
  }

  final lines = pubspec.readAsLinesSync();
  var flutterIndent = -1;
  var assetsIndent = -1;
  var assetsStart = -1;

  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      continue;
    }
    final indent = line.length - line.trimLeft().length;

    if (flutterIndent < 0 && RegExp(r'^flutter:\\s*(?:#.*)?$').hasMatch(trimmed)) {
      flutterIndent = indent;
      continue;
    }
    if (flutterIndent >= 0 && indent <= flutterIndent) {
      break;
    }
    if (flutterIndent >= 0 && assetsIndent < 0 && trimmed == 'assets:') {
      assetsIndent = indent;
      assetsStart = index + 1;
      break;
    }
  }

  if (assetsStart < 0) {
    return;
  }

  for (var index = assetsStart; index < lines.length; index++) {
    final line = lines[index];
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      continue;
    }
    final indent = line.length - line.trimLeft().length;
    if (indent <= assetsIndent) {
      break;
    }
    if (!trimmed.startsWith('- ')) {
      continue;
    }

    var declaredPath = trimmed.substring(2).trim();
    declaredPath = declaredPath.replaceFirst(RegExp(r'\\s+#.*$'), '');
    if ((declaredPath.startsWith("'") && declaredPath.endsWith("'")) ||
        (declaredPath.startsWith('"') && declaredPath.endsWith('"'))) {
      declaredPath = declaredPath.substring(1, declaredPath.length - 1);
    }
    declaredPath = declaredPath.replaceAll('\\\\', '/').replaceAll(RegExp(r'/+$'), '');
    if (declaredPath.isEmpty) {
      continue;
    }

    final normalized = declaredPath.startsWith('./')
        ? declaredPath.substring(2)
        : declaredPath;
    if (normalized == 'assets/source' ||
        normalized.startsWith('assets/source/') ||
        'assets/source'.startsWith('$normalized/')) {
      violations.add(
        'pubspec.yaml: assets/source/ must not be declared under flutter.assets',
      );
    }

    final declaredFile = File(_join(root, normalized));
    final declaredDirectory = Directory(_join(root, normalized));
    var containsTestPng = normalized.toLowerCase().endsWith('_test.png');
    if (!containsTestPng && declaredDirectory.existsSync()) {
      containsTestPng = _filesIn(declaredDirectory).any(
        (file) => file.path.toLowerCase().endsWith('_test.png'),
      );
    }
    if (!containsTestPng && declaredFile.existsSync()) {
      containsTestPng = declaredFile.path.toLowerCase().endsWith('_test.png');
    }
    if (containsTestPng) {
      violations.add(
        'pubspec.yaml: *_test.png must not be declared under flutter.assets',
      );
    }
  }
}

void _checkRandomUsage(Directory root, List<String> violations) {
  final coreDirectory = Directory(_join(root, 'lib/core'));
  for (final file in _filesIn(coreDirectory)) {
    if (!file.path.endsWith('.dart')) {
      continue;
    }

    final content = file.readAsStringSync();
    var usesUnseededRandom = _randomPattern.hasMatch(content);
    for (final match in _mathImportPattern.allMatches(content)) {
      final prefix = match.group(1);
      if (prefix == null) {
        continue;
      }
      final prefixedRandomPattern = RegExp(
        r'\b' + RegExp.escape(prefix) + r'\s*\.\s*Random\s*(?:\.\s*secure\s*)?\(',
      );
      usesUnseededRandom =
          usesUnseededRandom || prefixedRandomPattern.hasMatch(content);
    }

    if (usesUnseededRandom) {
      violations.add(
        '${_relative(root, file)}: Random and Random.secure() '
        'are forbidden in Core; use SeededRng instead',
      );
    }
  }
}

List<File> _filesIn(Directory directory) {
  if (!directory.existsSync()) {
    return const [];
  }
  return directory
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .toList();
}

String _join(Directory root, String relativePath) {
  return '${root.path}${Platform.pathSeparator}'
      '${relativePath.replaceAll('/', Platform.pathSeparator)}';
}

String _relative(Directory root, File file) {
  return file.path
      .substring(root.path.length + 1)
      .replaceAll(Platform.pathSeparator, '/');
}
,
);

/// Checks architecture, localization, asset, and wording rules.
List<String> checkProject(Directory root, {List<String>? forbiddenWords}) {
  final violations = <String>[];
  final words = forbiddenWords ?? _loadForbiddenWords(root, violations);

  _checkCoreImports(root, violations);
  _checkForbiddenIdentifiers(root, words, violations);
  _checkHardcodedUiStrings(root, violations);
  _checkLocalizationParity(root, violations);
  _checkAssetNames(root, violations);
  _checkRandomUsage(root, violations);

  violations.sort();
  return violations;
}

void main() {
  final violations = checkProject(Directory.current);
  if (violations.isEmpty) {
    stdout.writeln('Guardrail check passed.');
    return;
  }

  stderr.writeln('Guardrail check failed: ${violations.length} violation(s).');
  for (final violation in violations) {
    stderr.writeln('- $violation');
  }
  exitCode = 1;
}

List<String> _loadForbiddenWords(Directory root, List<String> violations) {
  final file = File(_join(root, 'tool/forbidden_words.txt'));
  if (!file.existsSync()) {
    violations.add('tool/forbidden_words.txt: forbidden-word list is missing');
    return const [];
  }

  return file
      .readAsLinesSync()
      .map((line) => line.trim().toLowerCase())
      .where((line) => line.isNotEmpty && !line.startsWith('#'))
      .toList();
}

void _checkCoreImports(Directory root, List<String> violations) {
  final coreDirectory = Directory(_join(root, 'lib/core'));
  for (final file in _filesIn(coreDirectory)) {
    if (!file.path.endsWith('.dart')) {
      continue;
    }

    final relativePath = _relative(root, file);
    final content = file.readAsStringSync();
    for (final match in _importPattern.allMatches(content)) {
      final uri = match.group(1);
      if (uri == null) {
        continue;
      }

      final forbidden =
          uri.startsWith('package:flutter/') ||
          uri.startsWith('package:flame/') ||
          uri == 'dart:ui' ||
          uri == 'dart:io';
      if (forbidden) {
        violations.add('$relativePath: forbidden Core import "$uri"');
      }
    }
  }
}

void _checkForbiddenIdentifiers(
  Directory root,
  List<String> forbiddenWords,
  List<String> violations,
) {
  final sourceFiles = <File>[
    ..._filesIn(Directory(_join(root, 'lib'))),
    ..._filesIn(Directory(_join(root, 'assets'))),
  ];

  for (final file in sourceFiles) {
    final relativePath = _relative(root, file);
    if (relativePath.endsWith('/.gitkeep')) {
      continue;
    }

    _addForbiddenTokens(
      relativePath,
      relativePath,
      forbiddenWords,
      violations,
      isPath: true,
    );

    final isDartSource =
        relativePath.startsWith('lib/') && relativePath.endsWith('.dart');
    final isAssetData =
        relativePath.startsWith('assets/data/') &&
        relativePath.endsWith('.json');
    final isArb =
        relativePath.startsWith('lib/l10n/') && relativePath.endsWith('.arb');

    if (isDartSource || isAssetData) {
      _addForbiddenTokens(
        relativePath,
        file.readAsStringSync(),
        forbiddenWords,
        violations,
      );
    } else if (isArb) {
      _checkArbIdentifiers(relativePath, file, forbiddenWords, violations);
    }
  }
}

void _checkArbIdentifiers(
  String relativePath,
  File file,
  List<String> forbiddenWords,
  List<String> violations,
) {
  try {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is! Map<String, Object?>) {
      violations.add('$relativePath: ARB root must be a JSON object');
      return;
    }

    for (final key in decoded.keys) {
      if (key.startsWith('@')) {
        continue;
      }
      _addForbiddenTokens(relativePath, key, forbiddenWords, violations);
    }
  } on FormatException {
    violations.add('$relativePath: invalid JSON/ARB file');
  }
}

void _addForbiddenTokens(
  String relativePath,
  String content,
  List<String> forbiddenWords,
  List<String> violations, {
  bool isPath = false,
}) {
  for (final match in _tokenPattern.allMatches(content)) {
    final token = match.group(0);
    if (token != null && _isForbiddenToken(token, forbiddenWords)) {
      violations.add(
        '$relativePath: forbidden '
        '${isPath ? 'path token' : 'identifier'} "$token"',
      );
    }
  }

  for (final word in forbiddenWords.where((entry) => entry.contains(' '))) {
    final pattern = RegExp(
      r'\b' + RegExp.escape(word) + r'\b',
      caseSensitive: false,
    );
    if (pattern.hasMatch(content)) {
      violations.add('$relativePath: forbidden phrase "$word"');
    }
  }
}

bool _isForbiddenToken(String token, List<String> forbiddenWords) {
  final normalized = token.toLowerCase();
  for (final entry in forbiddenWords) {
    if (entry.contains(' ')) {
      continue;
    }
    if (entry.endsWith('*')) {
      if (normalized.startsWith(entry.substring(0, entry.length - 1))) {
        return true;
      }
    } else if (normalized == entry) {
      return true;
    }
  }
  return false;
}

void _checkHardcodedUiStrings(Directory root, List<String> violations) {
  for (final relativeDirectory in ['lib/ui', 'lib/game']) {
    final directory = Directory(_join(root, relativeDirectory));
    for (final file in _filesIn(directory)) {
      if (!file.path.endsWith('.dart')) {
        continue;
      }

      final relativePath = _relative(root, file);
      final content = file.readAsStringSync();
      for (final match in _textLiteralPattern.allMatches(content)) {
        if (!_hasL10nIgnoreBefore(content, match.start)) {
          violations.add(
            '$relativePath: hardcoded Text literal; '
            'use an ARB key or add // l10n-ignore: reason',
          );
        }
      }
    }
  }
}

bool _hasL10nIgnoreBefore(String content, int offset) {
  final currentLineStart = content.lastIndexOf('\n', offset);
  if (currentLineStart < 0) {
    return false;
  }

  final previousLineStart = content.lastIndexOf('\n', currentLineStart - 1) + 1;
  final previousLine = content.substring(previousLineStart, currentLineStart);
  return previousLine.trim().startsWith('// l10n-ignore:') &&
      previousLine.trim().length > '// l10n-ignore:'.length;
}

void _checkLocalizationParity(Directory root, List<String> violations) {
  final german = File(_join(root, 'lib/l10n/app_de.arb'));
  final english = File(_join(root, 'lib/l10n/app_en.arb'));
  if (!german.existsSync() && !english.existsSync()) {
    return;
  }
  if (german.existsSync() != english.existsSync()) {
    violations.add('lib/l10n: app_de.arb and app_en.arb must both exist');
    return;
  }

  try {
    final germanJson = jsonDecode(german.readAsStringSync());
    final englishJson = jsonDecode(english.readAsStringSync());
    if (germanJson is! Map<String, Object?> ||
        englishJson is! Map<String, Object?>) {
      violations.add('lib/l10n: ARB roots must be JSON objects');
      return;
    }

    final germanSet = germanJson.keys
        .where((key) => !key.startsWith('@'))
        .toSet();
    final englishSet = englishJson.keys
        .where((key) => !key.startsWith('@'))
        .toSet();

    for (final key in germanSet.difference(englishSet)) {
      violations.add('lib/l10n/app_en.arb: missing key "$key"');
    }
    for (final key in englishSet.difference(germanSet)) {
      violations.add('lib/l10n/app_de.arb: missing key "$key"');
    }
  } on FormatException {
    violations.add('lib/l10n: invalid JSON/ARB file');
  }
}

void _checkAssetNames(Directory root, List<String> violations) {
  final imageDirectory = Directory(_join(root, 'assets/images'));
  for (final file in _filesIn(imageDirectory)) {
    final name = file.uri.pathSegments.isEmpty
        ? file.path
        : file.uri.pathSegments.last;
    if (name.toLowerCase().endsWith('.png') &&
        !_assetNamePattern.hasMatch(name)) {
      violations.add(
        '${_relative(root, file)}: PNG asset must use scene_object_variant.png',
      );
    }
  }
}

void _checkRandomUsage(Directory root, List<String> violations) {
  final coreDirectory = Directory(_join(root, 'lib/core'));
  for (final file in _filesIn(coreDirectory)) {
    if (!file.path.endsWith('.dart')) {
      continue;
    }
    if (_randomPattern.hasMatch(file.readAsStringSync())) {
      violations.add(
        '${_relative(root, file)}: use SeededRng instead of Random() in Core',
      );
    }
  }
}

List<File> _filesIn(Directory directory) {
  if (!directory.existsSync()) {
    return const [];
  }
  return directory
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .toList();
}

String _join(Directory root, String relativePath) {
  return '${root.path}${Platform.pathSeparator}'
      '${relativePath.replaceAll('/', Platform.pathSeparator)}';
}

String _relative(Directory root, File file) {
  return file.path
      .substring(root.path.length + 1)
      .replaceAll(Platform.pathSeparator, '/');
}
