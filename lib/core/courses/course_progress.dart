import 'package:growcrafter_academy/core/state/json_value.dart';

/// Persistent completion state for one course part.
final class CourseProgress {
  /// Creates a validated progress record.
  factory CourseProgress({
    required String courseId,
    required String partId,
    Set<String> readSectionIds = const {},
    Set<String> understoodSectionIds = const {},
    int examAttempts = 0,
    bool examPassed = false,
  }) {
    if (courseId.trim().isEmpty ||
        partId.trim().isEmpty ||
        examAttempts < 0 ||
        !readSectionIds.containsAll(understoodSectionIds)) {
      throw ArgumentError('Invalid course progress.');
    }
    return CourseProgress._(
      courseId: courseId,
      partId: partId,
      readSectionIds: Set.unmodifiable(readSectionIds),
      understoodSectionIds: Set.unmodifiable(understoodSectionIds),
      examAttempts: examAttempts,
      examPassed: examPassed,
    );
  }

  /// Restores a validated progress record.
  factory CourseProgress.fromJson(Map<String, Object?> json) {
    final attempts = json['examAttempts'];
    final passed = json['examPassed'];
    if (attempts is! int || passed is! bool) {
      throw const FormatException('Invalid course progress fields.');
    }
    return CourseProgress(
      courseId: json['courseId'] is String ? json['courseId']! as String : '',
      partId: json['partId'] is String ? json['partId']! as String : '',
      readSectionIds: readJsonStringArray(
        json['readSectionIds'],
        'readSectionIds',
      ).toSet(),
      understoodSectionIds: readJsonStringArray(
        json['understoodSectionIds'],
        'understoodSectionIds',
      ).toSet(),
      examAttempts: attempts,
      examPassed: passed,
    );
  }
  const CourseProgress._({
    required this.courseId,
    required this.partId,
    required this.readSectionIds,
    required this.understoodSectionIds,
    required this.examAttempts,
    required this.examPassed,
  });

  /// Course identifier.
  final String courseId;

  /// Part identifier.
  final String partId;

  /// Sections opened by the player.
  final Set<String> readSectionIds;

  /// Sections explicitly marked as understood.
  final Set<String> understoodSectionIds;

  /// Number of completed exam attempts.
  final int examAttempts;

  /// Whether this part's exam has been passed.
  final bool examPassed;

  /// Whether the part is complete under the current exam setting.
  bool isComplete({
    required bool examsEnabled,
    required Set<String> requiredBaseSectionIds,
  }) {
    if (examsEnabled) {
      return examPassed &&
          requiredBaseSectionIds.isNotEmpty &&
          readSectionIds.containsAll(requiredBaseSectionIds);
    }
    return requiredBaseSectionIds.isNotEmpty &&
        readSectionIds.containsAll(requiredBaseSectionIds) &&
        understoodSectionIds.containsAll(requiredBaseSectionIds);
  }

  /// Marks a section as opened.
  CourseProgress markSectionRead(String sectionId) {
    if (sectionId.trim().isEmpty) {
      throw ArgumentError.value(sectionId, 'sectionId');
    }
    return _copy(readSectionIds: {...readSectionIds, sectionId});
  }

  /// Marks a previously opened section as understood.
  CourseProgress markSectionUnderstood(String sectionId) {
    if (!readSectionIds.contains(sectionId)) {
      throw StateError('A section must be read before it can be understood.');
    }
    return _copy(understoodSectionIds: {...understoodSectionIds, sectionId});
  }

  /// Records an exam attempt without revoking an earlier pass.
  CourseProgress recordExamResult({required bool passed}) =>
      _copy(examAttempts: examAttempts + 1, examPassed: examPassed || passed);

  CourseProgress _copy({
    Set<String>? readSectionIds,
    Set<String>? understoodSectionIds,
    int? examAttempts,
    bool? examPassed,
  }) => CourseProgress(
    courseId: courseId,
    partId: partId,
    readSectionIds: readSectionIds ?? this.readSectionIds,
    understoodSectionIds: understoodSectionIds ?? this.understoodSectionIds,
    examAttempts: examAttempts ?? this.examAttempts,
    examPassed: examPassed ?? this.examPassed,
  );

  /// Serializes this progress record with sorted section lists.
  Map<String, Object?> toJson() => {
    'courseId': courseId,
    'partId': partId,
    'readSectionIds': readSectionIds.toList()..sort(),
    'understoodSectionIds': understoodSectionIds.toList()..sort(),
    'examAttempts': examAttempts,
    'examPassed': examPassed,
  };


}
