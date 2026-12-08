import 'dart:convert';
import 'dart:io';

/// A single violation found by the project guardrail checks.
class CheckIssue {
  /// Creates a guardrail issue.
  // ignore: unnecessary_type_name_in_constructor
  const CheckIssue({
    required this.code,
    required this.file,
    required this.line,
    required this.message,
  });

  /// Machine-readable category for this violation.
  final String code;

  /// Repository-relative file path containing this violation.
  final String file;

  /// One-based line number, or 1 for path-level violations.
  final int line;

  /// Human-readable explanation.
  final String message;

  @override
  String toString() => '$file:$line: $message';
}

/// Runs all repository guardrail checks against [root].
List<CheckIssue> checkProject(Directory root) {
  final checker = _ProjectChecker(root);
  return checker.run();
}

Future<void> main() async {
  final root = File.fromUri(Platform.script).parent.parent;
  final issues = checkProject(root);
  if (issues.isEmpty) {
    stdout.writeln('Project checks passed.');
    return;
  }

  for (final issue in issues) {
    stderr.writeln('${issue.code}: $issue');
  }
  stderr.writeln('${issues.length} project check(s) failed.');
  exitCode = 1;
}

class _ProjectChecker {
  // Keep the explicit type name for consistency with the project style.
  // ignore: unnecessary_type_name_in_constructor
  _ProjectChecker(this.root);

  final Directory root;
  final List<CheckIssue> _issues = [];

  List<CheckIssue> run() {
    _checkCoreImports();
    _checkForbiddenWords();
    _checkVisibleStrings();
    _checkArbParity();
    _checkAssetNames();
    _checkCoreRandomCalls();
    return List.unmodifiable(_issues);
  }

  void _checkCoreImports() {
    final coreDirectory = _directory('lib/core');
    if (!coreDirectory.existsSync()) {
      return;
    }

    final restrictedImport = RegExp(
      r'''^\s*(?:import|export|part)\s+['"](?:package:(?:flutter|flame)/|dart:(?:ui|io)['"])''',
      multiLine: true,
    );
    for (final file in _dartFiles(coreDirectory)) {
      final source = file.readAsStringSync();
      for (final match in restrictedImport.allMatches(source)) {
        _add(
          'core_import',
          file,
          _lineAt(source, match.start),
          'Core must not depend on Flutter, Flame, dart:ui, or dart:io.',
        );
      }
    }
  }

  void _checkForbiddenWords() {
    final listFile = _file('tool/forbidden_words.txt');
    if (!listFile.existsSync()) {
      _add(
        'forbidden_list',
        listFile,
        1,
        'Required forbidden-word list is missing.',
      );
      return;
    }

    final rules = listFile
        .readAsLinesSync()
        .map((line) => line.trim().toLowerCase())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toList();

    final libDirectory = _directory('lib');
    if (libDirectory.existsSync()) {
      for (final file in _allFiles(libDirectory)) {
        _checkForbiddenValue(file.uri.pathSegments.last, file, 1, rules);
        if (file.path.endsWith('.dart')) {
          final source = file.readAsStringSync();
          final code = _maskCommentsAndStrings(source);
          final identifierPattern = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');
          for (final match in identifierPattern.allMatches(code)) {
            _checkForbiddenValue(
              match.group(0)!,
              file,
              _lineAt(source, match.start),
              rules,
            );
          }
        }
      }
    }

    final imageDirectory = _directory('assets/images');
    if (imageDirectory.existsSync()) {
      for (final file in _allFiles(imageDirectory)) {
        if (file.uri.pathSegments.contains('_source')) {
          continue;
        }
        _checkForbiddenValue(file.uri.pathSegments.last, file, 1, rules);
      }
    }

    final manifest = _file('assets/manifest.json');
    if (manifest.existsSync()) {
      try {
        final decoded = jsonDecode(manifest.readAsStringSync());
        final entries = switch (decoded) {
          final Map<String, dynamic> value => value['assets'],
          final List<dynamic> value => value,
          _ => null,
        };
        if (entries is List<dynamic>) {
          for (final entry in entries) {
            if (entry is Map<String, dynamic>) {
              final id = entry['id'];
              if (id is String) {
                _checkForbiddenValue(id, manifest, 1, rules);
              }
            }
          }
        }
      } on FormatException catch (error) {
        _add('asset_manifest', manifest, 1, 'Invalid JSON: ${error.message}');
      }
    }
  }

  void _checkForbiddenValue(
    String value,
    File file,
    int line,
    List<String> rules,
  ) {
    final words = _splitIdentifier(value);
    final normalized = words.join(' ');
    for (final rule in rules) {
      final ruleWords = rule.replaceAll('*', '').split(RegExp(r'\s+'));
      final matches = rule.endsWith('*')
          ? words.any((word) => word.startsWith(ruleWords.first))
          : _containsPhrase(words, ruleWords);
      if (matches) {
        _add(
          'forbidden_word',
          file,
          line,
          'Forbidden term "${rule.replaceAll('*', '')}" in "$normalized".',
        );
        return;
      }
    }
  }

  void _checkVisibleStrings() {
    for (final directoryPath in ['lib/ui', 'lib/game']) {
      final directory = _directory(directoryPath);
      if (!directory.existsSync()) {
        continue;
      }

      for (final file in _dartFiles(directory)) {
        final source = file.readAsStringSync();
        final code = _maskCommentsAndStrings(source);
        final lines = source.split('\n');
        final textCall = RegExp(r'\bText\s*\(');
        final literal = RegExp(
          r'''^(?:\s*const\s*)?\s*(?:(?:'(?:\\.|[^'\\\n])*')|(?:"(?:\\.|[^"\\\n])*"))''',
        );
        for (final match in textCall.allMatches(code)) {
          final textArgument = literal.firstMatch(source.substring(match.end));
          if (textArgument == null) {
            continue;
          }
          final line = _lineAt(source, match.start);
          final currentLine = lines[line - 1];
          final previousLine = line > 1 ? lines[line - 2] : '';
          final ignore = RegExp(r'//\s*l10n-ignore:\s*\S+');
          if (!ignore.hasMatch(currentLine) && !ignore.hasMatch(previousLine)) {
            _add(
              'hardcoded_string',
              file,
              line,
              'Text widget has a string literal; use a localized value or '
                  '// l10n-ignore: reason.',
            );
          }
        }
      }
    }
  }

  void _checkArbParity() {
    final directory = _directory('lib/l10n');
    if (!directory.existsSync()) {
      return;
    }

    final german = _file('lib/l10n/app_de.arb');
    final english = _file('lib/l10n/app_en.arb');
    if (!german.existsSync() && !english.existsSync()) {
      return;
    }
    if (!german.existsSync() || !english.existsSync()) {
      _add(
        'arb_keys',
        !german.existsSync() ? german : english,
        1,
        'Both app_de.arb and app_en.arb are required.',
      );
      return;
    }

    try {
      final germanKeys = _arbKeys(german);
      final englishKeys = _arbKeys(english);
      final missingInEnglish = germanKeys.difference(englishKeys);
      final missingInGerman = englishKeys.difference(germanKeys);
      for (final key in missingInEnglish) {
        _add('arb_keys', english, 1, 'Missing translation key "$key".');
      }
      for (final key in missingInGerman) {
        _add('arb_keys', german, 1, 'Missing translation key "$key".');
      }
    } on FormatException catch (error) {
      _add('arb_keys', german, 1, 'Invalid ARB JSON: ${error.message}');
    }
  }

  Set<String> _arbKeys(File file) {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('ARB root must be a JSON object.');
    }
    return decoded.keys.where((key) => !key.startsWith('@')).toSet();
  }

  void _checkAssetNames() {
    final directory = _directory('assets/images');
    if (!directory.existsSync()) {
      return;
    }

    final validName = RegExp(r'^[a-z0-9]+(?:_[a-z0-9]+){2,}\.png$');
    for (final file in _allFiles(directory)) {
      if (file.uri.pathSegments.contains('_source') ||
          !file.path.toLowerCase().endsWith('.png')) {
        continue;
      }
      final name = file.uri.pathSegments.last;
      if (name == 'app_icon.png') {
        continue;
      }
      if (!validName.hasMatch(name)) {
        _add(
          'asset_name',
          file,
          1,
          'Asset filename must follow szene_objekt_variante.png.',
        );
      }
    }
  }

  void _checkCoreRandomCalls() {
    final coreDirectory = _directory('lib/core');
    if (!coreDirectory.existsSync()) {
      return;
    }

    final randomCall = RegExp(r'\bRandom\s*\(');
    for (final file in _dartFiles(coreDirectory)) {
      final source = file.readAsStringSync();
      final code = _maskCommentsAndStrings(source);
      for (final match in randomCall.allMatches(code)) {
        _add(
          'core_random',
          file,
          _lineAt(source, match.start),
          'Use SeededRng instead of Random() in Core.',
        );
      }
    }
  }

  Directory _directory(String relativePath) =>
      Directory(_join(root.path, relativePath));

  File _file(String relativePath) => File(_join(root.path, relativePath));

  List<File> _dartFiles(Directory directory) =>
      _allFiles(directory)
          .where((file) => file.path.endsWith('.dart'))
          .toList();

  List<File> _allFiles(Directory directory) => directory
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .toList();

  void _add(String code, File file, int line, String message) {
    final path = file.path.startsWith('${root.path}${Platform.pathSeparator}')
        ? file.path.substring(root.path.length + 1)
        : file.path;
    _issues.add(
      CheckIssue(code: code, file: path, line: line, message: message),
    );
  }
}

String _join(String first, String second) {
  final separator = Platform.pathSeparator;
  return '$first$separator${second.replaceAll('/', separator)}';
}

int _lineAt(String source, int offset) =>
    '\n'.allMatches(source.substring(0, offset)).length + 1;

List<String> _splitIdentifier(String value) {
  final separated = value.replaceAllMapped(
    RegExp('([a-z0-9])([A-Z])'),
    (match) => '${match[1]} ${match[2]}',
  );
  return RegExp('[A-Za-z0-9]+')
      .allMatches(separated)
      .map((match) => match.group(0)!.toLowerCase())
      .toList();
}

bool _containsPhrase(List<String> words, List<String> phrase) {
  if (phrase.isEmpty || phrase.length > words.length) {
    return false;
  }
  for (var start = 0; start <= words.length - phrase.length; start++) {
    var matches = true;
    for (var index = 0; index < phrase.length; index++) {
      if (words[start + index] != phrase[index]) {
        matches = false;
        break;
      }
    }
    if (matches) {
      return true;
    }
  }
  return false;
}

String _maskCommentsAndStrings(String source) =>
    _maskNonCode(source, maskStrings: true);

String _maskNonCode(String source, {required bool maskStrings}) {
  final output = StringBuffer();
  var index = 0;
  var inString = false;
  var quote = '';
  var tripleQuoted = false;

  while (index < source.length) {
    final character = source[index];
    if (inString) {
      if (maskStrings && character != '\n') {
        output.write(' ');
      } else {
        output.write(character);
      }
      if (character == r'\') {
        index++;
        if (index < source.length) {
          output.write(
            maskStrings && source[index] != '\n' ? ' ' : source[index],
          );
        }
      } else if (tripleQuoted &&
          source.startsWith('$quote$quote$quote', index)) {
        if (maskStrings) {
          output.write('  ');
        } else {
          output.write('$quote$quote');
        }
        index += 2;
        inString = false;
      } else if (!tripleQuoted && character == quote) {
        inString = false;
      }
      index++;
      continue;
    }

    if (source.startsWith('//', index)) {
      while (index < source.length && source[index] != '\n') {
        output.write(' ');
        index++;
      }
      continue;
    }
    if (source.startsWith('/*', index)) {
      output.write('  ');
      index += 2;
      while (index < source.length && !source.startsWith('*/', index)) {
        output.write(source[index] == '\n' ? '\n' : ' ');
        index++;
      }
      if (index < source.length) {
        output.write('  ');
        index += 2;
      }
      continue;
    }

    if (character == "'" || character == '"') {
      quote = character;
      tripleQuoted = source.startsWith('$quote$quote$quote', index);
      inString = true;
      if (maskStrings) {
        output.write(' ');
      } else {
        output.write(character);
      }
      if (tripleQuoted) {
        if (maskStrings) {
          output.write('  ');
        } else {
          output.write('$quote$quote');
        }
        index += 2;
      }
    } else {
      output.write(character);
    }
    index++;
  }
  return output.toString();
}
