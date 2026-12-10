import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_progress.dart';

void main() {
  group('CourseProgress', () {
    test(
      'requires every base section read and understood when exams are off',
      () {
        var progress = CourseProgress(
          courseId: 'indoor_basics',
          partId: 'part_1',
        ).markSectionRead('a').markSectionUnderstood('a');
        expect(
          progress.isComplete(
            examsEnabled: false,
            requiredBaseSectionIds: {'a', 'b'},
          ),
          isFalse,
        );
        progress = progress.markSectionRead('b').markSectionUnderstood('b');
        expect(
          progress.isComplete(
            examsEnabled: false,
            requiredBaseSectionIds: {'a', 'b'},
          ),
          isTrue,
        );
      },
    );

    test('requires a passed exam when exams are enabled', () {
      var progress = CourseProgress(
        courseId: 'indoor_basics',
        partId: 'part_1',
      );
      expect(
        progress.isComplete(
          examsEnabled: true,
          requiredBaseSectionIds: {'a'},
        ),
        isFalse,
      );
      progress = progress.recordExamResult(passed: false);
      expect(progress.examAttempts, 1);
      expect(progress.examPassed, isFalse);
      progress = progress.recordExamResult(passed: true);
      expect(progress.examPassed, isTrue);
      expect(
        progress.isComplete(examsEnabled: true, requiredBaseSectionIds: {'a'}),
        isFalse,
      );
      progress = progress.markSectionRead('a');
      expect(
        progress.isComplete(
          examsEnabled: true,
          requiredBaseSectionIds: {'a'},
        ),
        isTrue,
      );
      expect(progress.recordExamResult(passed: false).examPassed, isTrue);
    });

    test('requires reading before understanding and round-trips', () {
      final progress = CourseProgress(
        courseId: 'course',
        partId: 'part',
      ).markSectionRead('a').markSectionUnderstood('a');
      expect(
        () => CourseProgress(
          courseId: 'course',
          partId: 'part',
        ).markSectionUnderstood('a'),
        throwsStateError,
      );
      expect(
        CourseProgress.fromJson(progress.toJson()).toJson(),
        progress.toJson(),
      );
    });
  });
}
