import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/courses/course_progress.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_service.dart';

const Map<String, Object?> _mapping = {
  'courseId': 'indoor_basics',
  'parts': {
    'part_1': 'genetics',
    'part_2': 'substrate_pots',
    'part_3': 'lighting',
    'part_4': 'climate_tent',
    'part_5': 'watering',
    'part_6': 'nutrients',
    'part_7': 'harvest_post_harvest',
  },
};

void main() {
  final unlockMap = CourseUnlockMap.fromJson(_mapping);
  final allParts = {
    'part_1',
    'part_2',
    'part_3',
    'part_4',
    'part_5',
    'part_6',
    'part_7',
  };

  CoursePart part(String id) => CoursePart(
    id: id,
    titleKey: 'title_$id',
    base: [
      Section(
        id: 'section_$id',
        kind: SectionKind.markdown,
        contentRef: '$id.md',
        reviewStatus: ContentReviewStatus.approved,
        sources: const ['source_a', 'source_b'],
      ),
    ],
    questionPoolId: 'pool_$id',
  );

  CourseProgress passed(String id) => CourseProgress(
    courseId: 'indoor_basics',
    partId: id,
  ).markSectionRead('section_$id').recordExamResult(passed: true);

  group('CourseUnlockMap', () {
    test('covers every required part and category exactly once', () {
      expect(
        unlockMap.validateAgainst(
          expectedPartIds: allParts,
          expectedCategories: {
            'genetics',
            'substrate_pots',
            'lighting',
            'climate_tent',
            'watering',
            'nutrients',
            'harvest_post_harvest',
          },
        ),
        isEmpty,
      );
    });

    test('rejects duplicate category mappings', () {
      expect(
        () => CourseUnlockMap.fromJson({
          'courseId': 'indoor_basics',
          'parts': {'part_1': 'genetics', 'part_2': 'genetics'},
        }),
        throwsFormatException,
      );
    });
  });

  group('UnlockService', () {
    test('passed part unlocks one category idempotently', () {
      final first = UnlockService.completePart(
        progress: passed('part_1'),
        part: part('part_1'),
        courseType: CourseType.basic,
        examsEnabled: true,
        requiredBaseSectionIds: {'section_part_1'},
        coursePartIds: allParts,
        unlockMap: unlockMap,
        state: CourseUnlockState.initial(),
      );
      final second = UnlockService.completePart(
        progress: passed('part_1'),
        part: part('part_1'),
        courseType: CourseType.basic,
        examsEnabled: true,
        requiredBaseSectionIds: {'section_part_1'},
        coursePartIds: allParts,
        unlockMap: unlockMap,
        state: first,
      );
      expect(second.unlockedCategoryIds, {'genetics'});
      expect(second.completedPartKeys, {'indoor_basics/part_1'});
    });

    test('exams disabled uses read and understood completion', () {
      var progress = CourseProgress(
        courseId: 'indoor_basics',
        partId: 'part_1',
      ).markSectionRead('section_part_1');
      final incomplete = UnlockService.completePart(
        progress: progress,
        part: part('part_1'),
        courseType: CourseType.basic,
        examsEnabled: false,
        requiredBaseSectionIds: {'section_part_1'},
        coursePartIds: allParts,
        unlockMap: unlockMap,
        state: CourseUnlockState.initial(),
      );
      expect(incomplete.unlockedCategoryIds, isEmpty);
      progress = progress.markSectionUnderstood('section_part_1');
      final complete = UnlockService.completePart(
        progress: progress,
        part: part('part_1'),
        courseType: CourseType.basic,
        examsEnabled: false,
        requiredBaseSectionIds: {'section_part_1'},
        coursePartIds: allParts,
        unlockMap: unlockMap,
        state: incomplete,
      );
      expect(complete.unlockedCategoryIds, {'genetics'});
    });

    test('basic course completion unlocks future course placeholders', () {
      var state = CourseUnlockState.initial();
      for (final id in allParts) {
        state = UnlockService.completePart(
          progress: passed(id),
          part: part(id),
          courseType: CourseType.basic,
          examsEnabled: true,
          requiredBaseSectionIds: {'section_$id'},
          coursePartIds: allParts,
          unlockMap: unlockMap,
          state: state,
        );
      }
      expect(state.completedCourseIds, {'indoor_basics'});
      expect(
        state.unlockedCourseIds,
        containsAll(UnlockService.followUpCourseIds),
      );
      expect(state.growModeUnlocked, isFalse);
    });

    test('final exam unlocks grow mode only after all parts', () {
      final state = CourseUnlockState.initial();
      final failed = UnlockService.completeFinalExam(
        passed: false,
        examsEnabled: true,
        allIndoorPartsComplete: true,
        state: state,
      );
      expect(failed.growModeUnlocked, isFalse);
      final passedState = UnlockService.completeFinalExam(
        passed: true,
        examsEnabled: true,
        allIndoorPartsComplete: true,
        state: failed,
      );
      expect(passedState.growModeUnlocked, isTrue);
      expect(
        UnlockService.completeFinalExam(
          passed: false,
          examsEnabled: false,
          allIndoorPartsComplete: true,
          state: state,
        ).growModeUnlocked,
        isTrue,
      );
    });

    test('emits GrowModeUnlocked only on the transition to grow mode', () {
      final initial = CourseUnlockState.initial();
      final first = UnlockService.completeFinalExamWithEvents(
        passed: true,
        examsEnabled: true,
        allIndoorPartsComplete: true,
        state: initial,
      );
      expect(first.state.growModeUnlocked, isTrue);
      expect(first.events, hasLength(1));
      expect(first.events.single, isA<GrowModeUnlocked>());

      final repeated = UnlockService.completeFinalExamWithEvents(
        passed: true,
        examsEnabled: true,
        allIndoorPartsComplete: true,
        state: first.state,
      );
      expect(repeated.events, isEmpty);
    });

    test('unlock state round-trips', () {
      final state = CourseUnlockState.initial().copyWith(
        unlockedCategoryIds: {'genetics'},
        growModeUnlocked: true,
      );
      expect(
        CourseUnlockState.fromJson(state.toJson()).toJson(),
        state.toJson(),
      );
    });
  });
}
