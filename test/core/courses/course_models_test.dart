import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';

void main() {
  Section section(String id, ContentReviewStatus status) => Section(
    id: id,
    kind: SectionKind.markdown,
    contentRef: 'game_assets/runtime/content/de/indoor_basics/$id.md',
    reviewStatus: status,
    sources: const [
      'https://example.org/reference',
      'https://example.org/second',
      'https://example.org/third',
    ],
  );

  Course course({
    String id = 'indoor_basics',
    String sectionId = 'intro',
    ContentReviewStatus status = ContentReviewStatus.approved,
  }) => Course(
    id: id,
    type: CourseType.basic,
    track: CourseTrack.indoor,
    parts: [
      CoursePart(
        id: 'part_1',
        titleKey: 'course_part_one',
        base: [section(sectionId, status)],
        questionPoolId: 'pool_1',
      ),
    ],
  );

  group('CourseContentValidator', () {
    const validator = CourseContentValidator();

    test('accepts a sourced approved course for release', () {
      expect(validator.validate([course()], releaseBuild: true), isEmpty);
    });

    test('rejects duplicate IDs across the catalog', () {
      final errors = validator.validate([
        course(),
        course(sectionId: 'intro_2'),
      ], releaseBuild: false);
      expect(errors, contains('Duplicate course ID: indoor_basics'));
      expect(errors, contains('Duplicate course part ID: part_1'));
    });

    test('rejects duplicate section IDs', () {
      final errors = validator.validate([
        course(),
        course(id: 'another_course'),
      ], releaseBuild: false);
      expect(errors, contains('Duplicate section ID: intro'));
    });

    test('allows needsReview in development but not release', () {
      final draft = course(status: ContentReviewStatus.needsReview);
      expect(validator.validate([draft], releaseBuild: false), isEmpty);
      expect(
        validator.validate([draft], releaseBuild: true),
        contains('Section intro is not approved for release.'),
      );
    });

    test('rejects sections with fewer than three sources', () {
      final unsourced = Section(
        id: 'unsourced',
        kind: SectionKind.markdown,
        contentRef: 'content.md',
        reviewStatus: ContentReviewStatus.approved,
        sources: const ['https://example.org/one', 'https://example.org/two'],
      );
      final item = Course(
        id: 'course',
        type: CourseType.basic,
        track: CourseTrack.indoor,
        parts: [
          CoursePart(
            id: 'part',
            titleKey: 'part_title',
            base: [unsourced],
            questionPoolId: 'pool',
          ),
        ],
      );
      expect(
        validator.validate([item], releaseBuild: false),
        contains('Section unsourced requires at least three valid sources.'),
      );
    });
  });
}
