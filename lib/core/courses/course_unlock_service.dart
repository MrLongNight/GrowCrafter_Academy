import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/course_progress.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

export 'package:growcrafter_academy/core/courses/course_unlock_models.dart';

/// Applies course completion and final-exam rules without mutating state.
abstract final class UnlockService {
  /// Future courses unlocked after completing any basic course.
  static const followUpCourseIds = {
    'living_soil_basics',
    'rockwool_basics',
    'hydro_basics',
  };

  /// Completes a part and unlocks its mapped category exactly once.
  static CourseUnlockState completePart({
    required CourseProgress progress,
    required CoursePart part,
    required CourseType courseType,
    required bool examsEnabled,
    required Set<String> requiredBaseSectionIds,
    required Set<String> coursePartIds,
    required CourseUnlockMap unlockMap,
    required CourseUnlockState state,
  }) {
    if (progress.courseId != unlockMap.courseId ||
        progress.partId != part.id ||
        !coursePartIds.contains(part.id)) {
      throw ArgumentError('Progress, part and course mapping do not match.');
    }
    if (!progress.isComplete(
      examsEnabled: examsEnabled,
      requiredBaseSectionIds: requiredBaseSectionIds,
    )) {
      return state;
    }
    final category = unlockMap.categoryForPart(part.id);
    if (category == null) {
      throw StateError('No shop category mapped for course part ${part.id}.');
    }
    if (part.unlocksCategory != null && part.unlocksCategory != category) {
      throw StateError('Course part category conflicts with the unlock map.');
    }
    final completedParts = {
      ...state.completedPartKeys,
      '${progress.courseId}/${part.id}',
    };
    final allPartsComplete = coursePartIds.every(
      (partId) => completedParts.contains('${progress.courseId}/$partId'),
    );
    final completedCourses = {...state.completedCourseIds};
    final unlockedCourses = {...state.unlockedCourseIds};
    var growModeUnlocked = state.growModeUnlocked;
    if (allPartsComplete) {
      completedCourses.add(progress.courseId);
      if (courseType == CourseType.basic) {
        unlockedCourses.addAll(followUpCourseIds);
      }
      if (!examsEnabled && progress.courseId == 'indoor_basics') {
        growModeUnlocked = true;
      }
    }
    return state.copyWith(
      unlockedCategoryIds: {...state.unlockedCategoryIds, category},
      completedPartKeys: completedParts,
      completedCourseIds: completedCourses,
      unlockedCourseIds: unlockedCourses,
      growModeUnlocked: growModeUnlocked,
    );
  }

  /// Unlocks grow mode only after all seven parts and the final exam.
  static CourseUnlockState completeFinalExam({
    required bool passed,
    required bool examsEnabled,
    required bool allIndoorPartsComplete,
    required CourseUnlockState state,
  }) {
    if (!allIndoorPartsComplete ||
        (examsEnabled && !passed) ||
        state.growModeUnlocked) {
      return state;
    }
    return state.copyWith(growModeUnlocked: true);
  }

  /// Completes a part and emits an event if this transition unlocks grow mode.
  static CourseUnlockResult completePartWithEvents({
    required CourseProgress progress,
    required CoursePart part,
    required CourseType courseType,
    required bool examsEnabled,
    required Set<String> requiredBaseSectionIds,
    required Set<String> coursePartIds,
    required CourseUnlockMap unlockMap,
    required CourseUnlockState state,
  }) {
    final next = completePart(
      progress: progress,
      part: part,
      courseType: courseType,
      examsEnabled: examsEnabled,
      requiredBaseSectionIds: requiredBaseSectionIds,
      coursePartIds: coursePartIds,
      unlockMap: unlockMap,
      state: state,
    );
    return _resultWithTransitionEvent(state, next);
  }

  /// Completes the final exam and emits the grow-mode unlock event once.
  static CourseUnlockResult completeFinalExamWithEvents({
    required bool passed,
    required bool examsEnabled,
    required bool allIndoorPartsComplete,
    required CourseUnlockState state,
  }) => _resultWithTransitionEvent(
    state,
    completeFinalExam(
      passed: passed,
      examsEnabled: examsEnabled,
      allIndoorPartsComplete: allIndoorPartsComplete,
      state: state,
    ),
  );

  static CourseUnlockResult _resultWithTransitionEvent(
    CourseUnlockState previous,
    CourseUnlockState next,
  ) => CourseUnlockResult(
    state: next,
    events: !previous.growModeUnlocked && next.growModeUnlocked
        ? [const GrowModeUnlocked()]
        : const [],
  );

}
