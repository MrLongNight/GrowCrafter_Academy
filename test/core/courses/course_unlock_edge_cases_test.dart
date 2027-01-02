import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/course_progress.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_service.dart';

void main() {
  group('Course unlock edge cases', () {
    test(
      'completing the final part unlocks the course and follow-up paths',
      () {
        final result = _complete(
          partId: 'seminar',
          partIds: {'intro', 'seminar'},
          initial: CourseUnlockState(completedPartKeys: {'botany/intro'}),
        );

        expect(result.completedPartKeys, contains('botany/seminar'));
        expect(result.completedCourseIds, contains('botany'));
        expect(
          result.unlockedCourseIds,
          containsAll(UnlockService.followUpCourseIds),
        );
        expect(result.unlockedCategoryIds, contains('seminar_category'));
      },
    );

    test('completing an already completed part is idempotent', () {
      final initial = CourseUnlockState(
        completedPartKeys: {'botany/intro', 'botany/seminar'},
        completedCourseIds: {'botany'},
        unlockedCourseIds: UnlockService.followUpCourseIds,
        unlockedCategoryIds: {'intro_category', 'seminar_category'},
      );

      final result = _complete(
        partId: 'seminar',
        partIds: {'intro', 'seminar'},
        initial: initial,
      );

      expect(result.completedPartKeys, initial.completedPartKeys);
      expect(result.completedCourseIds, initial.completedCourseIds);
      expect(result.unlockedCourseIds, initial.unlockedCourseIds);
      expect(result.unlockedCategoryIds, initial.unlockedCategoryIds);
    });

    test('an incomplete part does not unlock its category or course', () {
      final state = UnlockService.completePart(
        progress: CourseProgress(courseId: 'botany', partId: 'intro'),
        part: _part('intro'),
        courseType: CourseType.basic,
        examsEnabled: false,
        requiredBaseSectionIds: {'section'},
        coursePartIds: {'intro'},
        unlockMap: _unlockMap(),
        state: CourseUnlockState.initial(),
      );

      expect(state.unlockedCategoryIds, isEmpty);
      expect(state.completedCourseIds, isEmpty);
      expect(state.unlockedCourseIds, isNot(contains('living_soil_basics')));
    });

    test('a passed final exam is still gated by all indoor parts', () {
      final state = UnlockService.completeFinalExam(
        passed: true,
        examsEnabled: true,
        allIndoorPartsComplete: false,
        state: CourseUnlockState.initial(),
      );

      expect(state.growModeUnlocked, isFalse);
    });

    test('a failed required final exam does not unlock grow mode', () {
      final state = UnlockService.completeFinalExam(
        passed: false,
        examsEnabled: true,
        allIndoorPartsComplete: true,
        state: CourseUnlockState.initial(),
      );

      expect(state.growModeUnlocked, isFalse);
    });
  });
}

CourseUnlockState _complete({
  required String partId,
  required Set<String> partIds,
  CourseUnlockState? initial,
}) {
  final progress = CourseProgress(
    courseId: 'botany',
    partId: partId,
    readSectionIds: {'section'},
    understoodSectionIds: {'section'},
  );
  return UnlockService.completePart(
    progress: progress,
    part: _part(partId),
    courseType: CourseType.basic,
    examsEnabled: false,
    requiredBaseSectionIds: {'section'},
    coursePartIds: partIds,
    unlockMap: _unlockMap(),
    state: initial ?? CourseUnlockState.initial(),
  );
}

CoursePart _part(String id) => CoursePart(
  id: id,
  titleKey: 'course.$id',
  questionPoolId: 'pool.$id',
  base: [
    Section(
      id: 'section',
      kind: SectionKind.markdown,
      contentRef: 'content/$id.md',
      reviewStatus: ContentReviewStatus.approved,
      sources: const ['source-a', 'source-b', 'source-c'],
    ),
  ],
);

CourseUnlockMap _unlockMap() => CourseUnlockMap.fromJson({
  'courseId': 'botany',
  'parts': {'intro': 'intro_category', 'seminar': 'seminar_category'},
});
