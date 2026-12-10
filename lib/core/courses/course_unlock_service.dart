import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/course_progress.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

/// Validated mapping from a course part to exactly one shop category.
final class CourseUnlockMap {
  /// Creates a validated unlock map.
  factory CourseUnlockMap.fromJson(Map<String, Object?> json) {
    final courseId = json['courseId'];
    if (courseId is! String || courseId.trim().isEmpty) {
      throw const FormatException('Invalid unlock-map course ID.');
    }
    final rawParts = readJsonObject(json['parts'], 'parts');
    final mapping = <String, String>{};
    for (final entry in rawParts.entries) {
      if (entry.key.trim().isEmpty ||
          entry.value is! String ||
          (entry.value! as String).trim().isEmpty) {
        throw const FormatException('Invalid course unlock mapping.');
      }
      mapping[entry.key] = entry.value! as String;
    }
    if (mapping.values.toSet().length != mapping.length) {
      throw const FormatException('Each shop category must be mapped once.');
    }
    return CourseUnlockMap._(courseId, Map.unmodifiable(mapping));
  }

  const CourseUnlockMap._(this.courseId, this.partToCategory);

  /// Course identifier covered by this map.
  final String courseId;

  /// Immutable part-to-category mapping.
  final Map<String, String> partToCategory;

  /// Returns the single category unlocked by [partId], if mapped.
  String? categoryForPart(String partId) => partToCategory[partId];

  /// Checks that every expected part and category appears exactly once.
  List<String> validateAgainst({
    required Set<String> expectedPartIds,
    required Set<String> expectedCategories,
  }) {
    final errors = <String>[];
    final parts = partToCategory.keys.toSet();
    final categories = partToCategory.values.toSet();
    if (expectedPartIds.difference(parts).isNotEmpty) {
      errors.add('Missing course parts.');
    }
    if (parts.difference(expectedPartIds).isNotEmpty) {
      errors.add('Unexpected course parts.');
    }
    if (expectedCategories.difference(categories).isNotEmpty) {
      errors.add('Missing shop categories.');
    }
    if (categories.difference(expectedCategories).isNotEmpty) {
      errors.add('Unexpected shop categories.');
    }
    if (partToCategory.length != expectedPartIds.length) {
      errors.add('Each course part must map to exactly one category.');
    }
    return List.unmodifiable(errors);
  }
}

/// Persisted set of course unlocks and completion flags.
final class CourseUnlockState {
  /// Creates a validated unlock state.
  factory CourseUnlockState({
    Set<String> unlockedCategoryIds = const {},
    Set<String> completedPartKeys = const {},
    Set<String> completedCourseIds = const {},
    Set<String> unlockedCourseIds = const {'indoor_basics', 'outdoor_basics'},
    bool growModeUnlocked = false,
  }) => CourseUnlockState._(
    unlockedCategoryIds: Set.unmodifiable(unlockedCategoryIds),
    completedPartKeys: Set.unmodifiable(completedPartKeys),
    completedCourseIds: Set.unmodifiable(completedCourseIds),
    unlockedCourseIds: Set.unmodifiable(unlockedCourseIds),
    growModeUnlocked: growModeUnlocked,
  );

  /// Creates an empty state with both basic courses available.
  factory CourseUnlockState.initial() => CourseUnlockState();

  /// Restores unlock state.
  factory CourseUnlockState.fromJson(Map<String, Object?> json) {
    final growModeUnlocked = json['growModeUnlocked'];
    if (growModeUnlocked is! bool) {
      throw const FormatException('Invalid growModeUnlocked flag.');
    }
    return CourseUnlockState(
      unlockedCategoryIds: readJsonStringArray(
        json['unlockedCategoryIds'],
        'unlockedCategoryIds',
      ).toSet(),
      completedPartKeys: readJsonStringArray(
        json['completedPartKeys'],
        'completedPartKeys',
      ).toSet(),
      completedCourseIds: readJsonStringArray(
        json['completedCourseIds'],
        'completedCourseIds',
      ).toSet(),
      unlockedCourseIds: readJsonStringArray(
        json['unlockedCourseIds'],
        'unlockedCourseIds',
      ).toSet(),
      growModeUnlocked: growModeUnlocked,
    );
  }
  const CourseUnlockState._({
    required this.unlockedCategoryIds,
    required this.completedPartKeys,
    required this.completedCourseIds,
    required this.unlockedCourseIds,
    required this.growModeUnlocked,
  });

  /// Shop categories already unlocked.
  final Set<String> unlockedCategoryIds;

  /// Completed course/part composite keys.
  final Set<String> completedPartKeys;

  /// Courses completed in full.
  final Set<String> completedCourseIds;

  /// Courses available to the player, including future placeholders.
  final Set<String> unlockedCourseIds;

  /// Whether the grow simulation mode is available.
  final bool growModeUnlocked;

  /// Returns a new state with selected fields replaced.
  CourseUnlockState copyWith({
    Set<String>? unlockedCategoryIds,
    Set<String>? completedPartKeys,
    Set<String>? completedCourseIds,
    Set<String>? unlockedCourseIds,
    bool? growModeUnlocked,
  }) => CourseUnlockState(
    unlockedCategoryIds: unlockedCategoryIds ?? this.unlockedCategoryIds,
    completedPartKeys: completedPartKeys ?? this.completedPartKeys,
    completedCourseIds: completedCourseIds ?? this.completedCourseIds,
    unlockedCourseIds: unlockedCourseIds ?? this.unlockedCourseIds,
    growModeUnlocked: growModeUnlocked ?? this.growModeUnlocked,
  );

  /// Serializes unlock state with deterministic ordering.
  Map<String, Object?> toJson() => {
    'unlockedCategoryIds': unlockedCategoryIds.toList()..sort(),
    'completedPartKeys': completedPartKeys.toList()..sort(),
    'completedCourseIds': completedCourseIds.toList()..sort(),
    'unlockedCourseIds': unlockedCourseIds.toList()..sort(),
    'growModeUnlocked': growModeUnlocked,
  };

}


/// Result of a course unlock transition and the events it emitted.
final class CourseUnlockResult {
  /// Creates an unlock result.
  CourseUnlockResult({required this.state, List<GameEvent> events = const []})
    : events = List.unmodifiable(events);

  /// Updated unlock state.
  final CourseUnlockState state;

  /// Events emitted by this transition.
  final List<GameEvent> events;
}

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
