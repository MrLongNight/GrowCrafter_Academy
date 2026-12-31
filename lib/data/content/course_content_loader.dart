import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/services/app_logger.dart';

/// Reads an asset by its bundle-relative path; returns null when it is absent.
typedef ContentAssetReader = Future<String?> Function(String path);

/// Parsed Markdown content and its reviewed front matter.
final class CourseContentDocument {
  /// Creates a parsed content document.
  const CourseContentDocument({
    required this.id,
    required this.title,
    required this.learningGoals,
    required this.sources,
    required this.reviewStatus,
    required this.updatedAt,
    required this.markdown,
    required this.language,
    required this.usedFallback,
  });

  /// Stable content ID.
  final String id;

  /// Human-readable title.
  final String title;

  /// Learning goals stated in the front matter.
  final List<String> learningGoals;

  /// Source references stated in the front matter.
  final List<String> sources;

  /// Editorial status.
  final ContentReviewStatus reviewStatus;

  /// ISO date of the last content update.
  final String updatedAt;

  /// Markdown body without front matter.
  final String markdown;

  /// Language actually loaded.
  final String language;

  /// Whether German fallback was used.
  final bool usedFallback;
}

/// Loads course Markdown assets with a German fallback.
final class CourseContentLoader {
  /// Creates a loader with injected asset access and logging.
  const CourseContentLoader({
    required ContentAssetReader readAsset,
    required AppLogger logger,
    required this.releaseBuild,
  }) : _assetReader = readAsset,
       _appLogger = logger;

  final ContentAssetReader _assetReader;
  final AppLogger _appLogger;

  /// Whether unapproved content must be rejected.
  final bool releaseBuild;

  /// Loads one course part, falling back from English to German.
  Future<CourseContentDocument> loadPart({
    required String courseId,
    required String partId,
    required String language,
  }) async {
    _validatePathSegment(courseId, 'courseId');
    _validatePathSegment(partId, 'partId');
    final requestedLanguage = language == 'en' ? 'en' : 'de';
    var resolvedLanguage = requestedLanguage;
    var path = _assetPath(resolvedLanguage, courseId, partId);
    var source = await _assetReader(path);
    var usedFallback = false;

    if (source == null && requestedLanguage != 'de') {
      resolvedLanguage = 'de';
      path = _assetPath(resolvedLanguage, courseId, partId);
      source = await _assetReader(path);
      usedFallback = source != null;
      if (usedFallback) {
        _appLogger.warning(
          'English course content missing; using German fallback.',
          tag: 'content',
        );
      }
    }
    if (source == null) {
      throw FormatException('Course content not found: $path');
    }

    final document = _parse(source, resolvedLanguage, usedFallback);
    final isApproved = document.reviewStatus == ContentReviewStatus.approved;
    if (releaseBuild && !isApproved) {
      throw FormatException(
        'Unapproved content cannot be loaded in a release build: ${document.id}',
      );
    }
    return document;
  }

  static String _assetPath(String language, String courseId, String partId) =>
      'game_assets/runtime/content/$language/$courseId/$partId.md';

  static void _validatePathSegment(String value, String field) {
    if (value.isEmpty ||
        value == '.' ||
        value == '..' ||
        value.contains('/') ||
        value.codeUnits.contains(92)) {
      throw ArgumentError.value(value, field, 'Invalid asset path segment.');
    }
  }

  static CourseContentDocument _parse(
    String source,
    String language,
    bool usedFallback,
  ) {
    final normalized = source.replaceAll(String.fromCharCode(13), '');
    if (!normalized.startsWith('---\n')) {
      throw const FormatException('Missing YAML front matter.');
    }
    final closing = normalized.indexOf('\n---\n', 4);
    if (closing < 0) {
      throw const FormatException('Unclosed YAML front matter.');
    }

    final metadata = _parseFrontMatter(normalized.substring(4, closing));
    final body = normalized.substring(closing + 5).trim();
    final id = _requiredScalar(metadata, 'id');
    final title = _requiredScalar(metadata, 'title');
    final updatedAt = _requiredScalar(metadata, 'updatedAt');
    final goals = _requiredList(metadata, 'learningGoals');
    final sources = _requiredList(metadata, 'sources');
    final statusName = _requiredScalar(metadata, 'reviewStatus');
    final status = ContentReviewStatus.values.where(
      (value) => value.name == statusName,
    );
    if (status.isEmpty) {
      throw FormatException('Unknown reviewStatus: $statusName');
    }
    if (goals.isEmpty || sources.toSet().length < 3 || body.isEmpty) {
      throw const FormatException(
        'Content requires goals, three independent sources and a Markdown body.',
      );
    }
    return CourseContentDocument(
      id: id,
      title: title,
      learningGoals: List<String>.unmodifiable(goals),
      sources: List<String>.unmodifiable(sources),
      reviewStatus: status.first,
      updatedAt: updatedAt,
      markdown: body,
      language: language,
      usedFallback: usedFallback,
    );
  }

  static Map<String, Object> _parseFrontMatter(String source) {
    final result = <String, Object>{};
    String? activeList;
    for (final rawLine in source.split('\n')) {
      if (rawLine.trim().isEmpty || rawLine.trimLeft().startsWith('#')) {
        continue;
      }
      if (rawLine.startsWith('  - ')) {
        if (activeList == null) {
          throw const FormatException('List item without a list key.');
        }
        final list = result[activeList];
        if (list is! List<String>) {
          throw const FormatException('Invalid front matter list.');
        }
        list.add(_unquote(rawLine.substring(4)));
        continue;
      }
      final separator = rawLine.indexOf(':');
      if (separator <= 0) {
        throw FormatException('Invalid front matter line: $rawLine');
      }
      final key = rawLine.substring(0, separator).trim();
      final value = rawLine.substring(separator + 1).trim();
      if (result.containsKey(key)) {
        throw FormatException('Duplicate front matter key: $key');
      }
      if (value.isEmpty) {
        result[key] = <String>[];
        activeList = key;
      } else {
        result[key] = _unquote(value);
        activeList = null;
      }
    }
    return result;
  }

  static String _requiredScalar(Map<String, Object> data, String key) {
    final value = data[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing or invalid front matter field: $key');
    }
    return value;
  }

  static List<String> _requiredList(Map<String, Object> data, String key) {
    final value = data[key];
    if (value is! List<String> || value.any((item) => item.trim().isEmpty)) {
      throw FormatException('Missing or invalid front matter list: $key');
    }
    return value;
  }

  static String _unquote(String value) {
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      return value.substring(1, value.length - 1);
    }
    return value;
  }
}
