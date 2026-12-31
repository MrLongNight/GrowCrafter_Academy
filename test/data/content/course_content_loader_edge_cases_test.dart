import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/data/content/course_content_loader.dart';
import 'package:growcrafter_academy/data/logging/memory_app_logger.dart';

const _validNeedsReview = '''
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

CourseContentLoader _loader(ContentAssetReader reader) => CourseContentLoader(
  readAsset: reader,
  logger: MemoryAppLogger(),
  releaseBuild: false,
);

void main() {
  group('CourseContentLoader edge cases', () {
    test('rejects a document without front matter', () async {
      final loader = _loader((_) async => '# No metadata');
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects malformed front matter structure', () async {
      final loader = _loader((_) async => '---\\nid: only-one-line\\n# body');
      await expectLater(
        loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'de',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('reports the resolved asset path when the asset is missing', () async {
      String? requestedPath;
      final loader = _loader((path) async {
        requestedPath = path;
        return null;
      });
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
            contains('game_assets/runtime/content/de/indoor_basics/part_1.md'),
          ),
        ),
      );
      expect(
        requestedPath,
        'game_assets/runtime/content/de/indoor_basics/part_1.md',
      );
    });

    test(
      'falls back from English to German and preserves needsReview',
      () async {
        final requestedPaths = <String>[];
        final loader = _loader((path) async {
          requestedPaths.add(path);
          return path.contains('/de/') ? _validNeedsReview : null;
        });

        final document = await loader.loadPart(
          courseId: 'indoor_basics',
          partId: 'part_1',
          language: 'en',
        );

        expect(requestedPaths, [
          'game_assets/runtime/content/en/indoor_basics/part_1.md',
          'game_assets/runtime/content/de/indoor_basics/part_1.md',
        ]);
        expect(document.language, 'de');
        expect(document.usedFallback, isTrue);
        expect(document.reviewStatus, ContentReviewStatus.needsReview);
      },
    );

    test('normalizes unsupported language requests to German', () async {
      String? requestedPath;
      final loader = _loader((path) async {
        requestedPath = path;
        return _validNeedsReview;
      });

      final document = await loader.loadPart(
        courseId: 'indoor_basics',
        partId: 'part_1',
        language: 'fr',
      );

      expect(
        requestedPath,
        'game_assets/runtime/content/de/indoor_basics/part_1.md',
      );
      expect(document.language, 'de');
      expect(document.usedFallback, isFalse);
    });
  });
}
