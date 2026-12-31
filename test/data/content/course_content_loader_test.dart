import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/data/content/course_content_loader.dart';
import 'package:growcrafter_academy/data/logging/memory_app_logger.dart';

const _approved = '''
---
id: indoor_basics_intro
title: Introduction
updatedAt: 2026-12-10
reviewStatus: approved
learningGoals:
  - Understand the course structure
sources:
  - https://example.org/one
  - https://example.edu/two
  - https://reference.net/three
---
# Welcome

Course introduction.
''';

const _needsReview = '''
---
id: indoor_basics_intro
title: Introduction
updatedAt: 2026-12-10
reviewStatus: needsReview
learningGoals:
  - Understand the course structure
sources:
  - https://example.org/one
  - https://example.edu/two
  - https://reference.net/three
---
# Welcome
Draft content.
''';

void main() {
  group('CourseContentLoader', () {
    test('loads requested language and parses metadata', () async {
      final logger = MemoryAppLogger();
      final loader = CourseContentLoader(
        readAsset: (path) async => path.contains('/en/')
            ? _approved.replaceFirst('Introduction', 'Introduction EN')
            : null,
        logger: logger,
        releaseBuild: true,
      );
      final result = await loader.loadPart(
        courseId: 'indoor_basics',
        partId: 'part_1',
        language: 'en',
      );
      expect(result.id, 'indoor_basics_intro');
      expect(result.title, 'Introduction EN');
      expect(result.language, 'en');
      expect(result.usedFallback, isFalse);
      expect(result.learningGoals, ['Understand the course structure']);
      expect(result.sources, hasLength(3));
      expect(result.reviewStatus, ContentReviewStatus.approved);
      expect(result.markdown, contains('# Welcome'));
    });

    test('falls back to German and records a warning', () async {
      final logger = MemoryAppLogger();
      final loader = CourseContentLoader(
        readAsset: (path) async => path.contains('/de/') ? _approved : null,
        logger: logger,
        releaseBuild: true,
      );
      final result = await loader.loadPart(
        courseId: 'indoor_basics',
        partId: 'part_1',
        language: 'en',
      );
      expect(result.language, 'de');
      expect(result.usedFallback, isTrue);
      expect(logger.recentEntries.single, contains('German fallback'));
    });

    test('rejects unapproved content in release builds', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async => _needsReview,
        logger: MemoryAppLogger(),
        releaseBuild: true,
      );
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsFormatException,
      );
    });

    test('allows content awaiting review in development builds', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async => _needsReview,
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      final result = await loader.loadPart(
        courseId: 'indoor_basics',
        partId: 'part_1',
        language: 'de',
      );
      expect(result.reviewStatus, ContentReviewStatus.needsReview);
    });

    test('rejects content with fewer than three sources', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async =>
            _approved.replaceAll('  - https://reference.net/three\n', ''),
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsFormatException,
      );
    });

    test('rejects path traversal', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async => _approved,
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      await expectLater(
        loader.loadPart(
          courseId: '../private',
          partId: 'part_1',
          language: 'de',
        ),
        throwsArgumentError,
      );
    });


    test('rejects fewer than three independent sources', () async {
      final duplicateSources = _approved.replaceAll(
        'https://reference.net/three',
        'https://example.org/one',
      );
      final loader = CourseContentLoader(
        readAsset: (_) async => duplicateSources,
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsFormatException,
      );
    });

    test('returns a clear error when the asset is missing', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async => null,
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Course content not found'),
          ),
        ),
      );
    });

    test('rejects malformed or incomplete front matter', () async {
      final loader = CourseContentLoader(
        readAsset: (_) async => '---\nid: missing_end',
        logger: MemoryAppLogger(),
        releaseBuild: false,
      );
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsFormatException,
      );
    });
  });
}
