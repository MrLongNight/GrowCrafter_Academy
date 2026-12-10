/// Course-domain models shared by the content loader and learning UI.
enum CourseType {
  /// Introductory course for essential knowledge.
  basic,

  /// Course for deeper subject knowledge.
  advanced,

  /// Expert-level course.
  expert,

  /// Optional focused learning session.
  seminar,
}

/// Supported learning tracks.
enum CourseTrack {
  /// Indoor growing track.
  indoor,

  /// Outdoor growing track.
  outdoor,

  /// Living-soil course track.
  livingSoil,

  /// Rockwool course track.
  rockwool,

  /// Hydroponic course track.
  hydro,
}

/// Editorial state of a learning section.
enum ContentReviewStatus {
  /// Initial editorial draft.
  draft,

  /// Awaiting factual or editorial review.
  needsReview,

  /// Reviewed and permitted for release.
  approved,
}

/// Kind of content rendered by a course reader.
enum SectionKind {
  /// Markdown text content.
  markdown,

  /// Interactive learning element.
  interactive,

  /// Video content reference.
  video,

  /// Static image content reference.
  image,
}

/// A single sourced learning section.
final class Section {
  /// Creates a validated section reference.
  Section({
    required this.id,
    required this.kind,
    required this.contentRef,
    required this.reviewStatus,
    required List<String> sources,
  }) : sources = List<String>.unmodifiable(sources) {
    if (id.trim().isEmpty || contentRef.trim().isEmpty) {
      throw ArgumentError('Section ID and content reference are required.');
    }
  }

  /// Stable section identifier.
  final String id;

  /// Presentation kind.
  final SectionKind kind;

  /// Relative content asset path.
  final String contentRef;

  /// Editorial approval state.
  final ContentReviewStatus reviewStatus;

  /// References supporting the section.
  final List<String> sources;
}

/// One part of a course, split into required and optional sections.
final class CoursePart {
  /// Creates a course part.
  CoursePart({
    required this.id,
    required this.titleKey,
    required this.questionPoolId,
    required List<Section> base,
    List<Section> deepDive = const [],
    this.unlocksCategory,
  }) : base = List<Section>.unmodifiable(base),
       deepDive = List<Section>.unmodifiable(deepDive) {
    if (id.trim().isEmpty ||
        titleKey.trim().isEmpty ||
        questionPoolId.trim().isEmpty ||
        this.base.isEmpty) {
      throw ArgumentError('Course part requires IDs and base sections.');
    }
  }

  /// Stable part identifier.
  final String id;

  /// Localization key for the part title.
  final String titleKey;

  /// Required sections.
  final List<Section> base;

  /// Optional deep-dive sections.
  final List<Section> deepDive;

  /// Category unlocked after successful completion, if any.
  final String? unlocksCategory;

  /// Identifier of the associated question pool.
  final String questionPoolId;
}

/// A learning course and its ordered parts.
final class Course {
  /// Creates a course.
  Course({
    required this.id,
    required this.type,
    required this.track,
    required List<CoursePart> parts,
  }) : parts = List<CoursePart>.unmodifiable(parts) {
    if (id.trim().isEmpty || this.parts.isEmpty) {
      throw ArgumentError('Course requires an ID and at least one part.');
    }
  }

  /// Stable course identifier.
  final String id;

  /// Course difficulty/type.
  final CourseType type;

  /// Subject track.
  final CourseTrack track;

  /// Ordered course parts.
  final List<CoursePart> parts;
}

/// Validates course identity, source coverage and release eligibility.
final class CourseContentValidator {
  /// Creates a validator.
  const CourseContentValidator();

  /// Returns all validation errors; an empty list means the catalog is valid.
  List<String> validate(
    Iterable<Course> courses, {
    required bool releaseBuild,
  }) {
    final errors = <String>[];
    final courseIds = <String>{};
    final partIds = <String>{};
    final sectionIds = <String>{};

    for (final course in courses) {
      if (!courseIds.add(course.id)) {
        errors.add('Duplicate course ID: ${course.id}');
      }
      for (final part in course.parts) {
        if (!partIds.add(part.id)) {
          errors.add('Duplicate course part ID: ${part.id}');
        }
        for (final section in [...part.base, ...part.deepDive]) {
          if (!sectionIds.add(section.id)) {
            errors.add('Duplicate section ID: ${section.id}');
          }
          if (section.sources.length < 3 ||
              section.sources.any((source) => source.trim().isEmpty)) {
            errors.add(
              'Section ${section.id} requires at least three valid sources.',
            );
          }
          if (releaseBuild &&
              section.reviewStatus != ContentReviewStatus.approved) {
            errors.add('Section ${section.id} is not approved for release.');
          }
        }
      }
    }
    return List<String>.unmodifiable(errors);
  }
}
