import 'package:growcrafter_academy/core/state/json_value.dart';

/// Read-only, versioned representation of the Academy skill-tree asset.
///
/// This model intentionally does not alter course progress, exam state or
/// shop unlocks. It keeps the source document intact while exposing the
/// hierarchy and stable IDs needed by later adapters.
final class AcademySkillTree {
  /// Restores a validated skill tree from its JSON representation.
  factory AcademySkillTree.fromJson(Map<String, Object?> json) {
    final schemaVersion = _requiredString(json, 'schema_version');
    if (schemaVersion != '1.1.0') {
      throw FormatException(
        'Unsupported Academy skill-tree schema: $schemaVersion',
      );
    }

    final rawTracks = json['tracks'];
    final rawSeminars = json['special_seminars'];
    if (rawTracks is! List || rawTracks.isEmpty || rawSeminars is! List) {
      throw const FormatException('Invalid skill-tree tracks or seminars.');
    }

    final tracks = <AcademySkillTrack>[];
    final trackIds = <String>{};
    final stageIds = <String>{};
    final unitIds = <String>{};
    for (final rawTrack in rawTracks) {
      final trackJson = readJsonObject(rawTrack, 'skill-tree track');
      final trackId = _requiredString(trackJson, 'track_id');
      if (!trackIds.add(trackId)) {
        throw FormatException('Duplicate skill-tree track ID: $trackId.');
      }
      final rawStages = trackJson['stages'];
      if (rawStages is! List || rawStages.isEmpty) {
        throw FormatException('Track $trackId must contain stages.');
      }
      final trackSlug = _optionalString(trackJson, 'slug');
      final trackTitle = _optionalString(trackJson, 'title');
      final shopDomain = _optionalString(trackJson, 'shop_domain');
      final isMvpCore = _optionalBool(trackJson, 'is_mvp_core');
      final stages = <AcademySkillStage>[];
      for (final rawStage in rawStages) {
        final stageJson = readJsonObject(rawStage, 'skill-tree stage');
        final stageId = _requiredString(stageJson, 'stage_id');
        if (!stageIds.add(stageId)) {
          throw FormatException('Duplicate skill-tree stage ID: $stageId.');
        }
        final tier = _optionalPositiveInt(stageJson, 'tier', fallback: 1);
        final tierLabel = _optionalString(stageJson, 'tier_label');
        final prerequisiteStageIds = _optionalStringList(
          stageJson,
          'prerequisite_stage_ids',
        );
        final rawUnits = stageJson['units'];
        if (rawUnits is! List || rawUnits.isEmpty) {
          throw FormatException('Stage $stageId must contain units.');
        }
        final units = <AcademySkillUnit>[];
        for (final rawUnit in rawUnits) {
          final unitJson = readJsonObject(rawUnit, 'skill-tree unit');
          final unitId = _requiredString(unitJson, 'unit_id');
          if (!unitIds.add(unitId)) {
            throw FormatException('Duplicate skill-tree unit ID: $unitId.');
          }
          final unitTitle = _optionalString(unitJson, 'title');
          final unlocksCategories = _optionalStringList(
            unitJson,
            'unlocks_categories',
          );
          units.add(
            AcademySkillUnit._(
              id: unitId,
              title: unitTitle,
              unlocksCategories: unlocksCategories,
            ),
          );
        }
        stages.add(
          AcademySkillStage._(
            id: stageId,
            tier: tier,
            tierLabel: tierLabel,
            prerequisiteStageIds: prerequisiteStageIds,
            units: units,
          ),
        );
      }
      tracks.add(
        AcademySkillTrack._(
          id: trackId,
          slug: trackSlug,
          title: trackTitle,
          shopDomain: shopDomain,
          isMvpCore: isMvpCore,
          stages: stages,
        ),
      );
    }

    final seminars = <AcademySkillSeminar>[];
    final seminarIds = <String>{};
    for (final rawSeminar in rawSeminars) {
      final seminarJson = readJsonObject(rawSeminar, 'special seminar');
      final seminarId = _requiredString(seminarJson, 'seminar_id');
      final unitsCount = seminarJson['units_count'];
      if (!seminarIds.add(seminarId) || unitsCount is! int || unitsCount <= 0) {
        throw FormatException('Invalid or duplicate seminar: $seminarId.');
      }
      final seminarTitle = _optionalString(seminarJson, 'title');
      final recommendedPrerequisite =
          seminarJson['recommended_prerequisite'] is String
          ? seminarJson['recommended_prerequisite']! as String
          : null;
      final unlocksCategories = _optionalStringList(
        seminarJson,
        'unlocks_categories',
      );
      seminars.add(
        AcademySkillSeminar._(
          id: seminarId,
          title: seminarTitle,
          unitsCount: unitsCount,
          recommendedPrerequisite: recommendedPrerequisite,
          unlocksCategories: unlocksCategories,
        ),
      );
    }

    return AcademySkillTree._(
      schemaVersion: schemaVersion,
      tracks: tracks,
      specialSeminars: seminars,
      unitIds: unitIds,
      rawJson: json,
    );
  }

  AcademySkillTree._({
    required this.schemaVersion,
    required List<AcademySkillTrack> tracks,
    required List<AcademySkillSeminar> specialSeminars,
    required Set<String> unitIds,
    required Map<String, Object?> rawJson,
  }) : tracks = List.unmodifiable(tracks),
       specialSeminars = List.unmodifiable(specialSeminars),
       unitIds = Set.unmodifiable(unitIds),
       _rawJson = freezeJsonObject(rawJson);

  /// Schema version supported by this parser.
  final String schemaVersion;

  /// Ordered top-level learning tracks.
  final List<AcademySkillTrack> tracks;

  /// Optional focused seminars described by the source asset.
  final List<AcademySkillSeminar> specialSeminars;

  /// All unique learning-unit IDs in the main tracks.
  final Set<String> unitIds;

  /// All valid product unlock identifiers, including special seminars.
  Set<String> get unlockIds => {
    ...unitIds,
    ...specialSeminars.map((seminar) => seminar.id),
  };

  final Map<String, Object?> _rawJson;

  /// All stages in track and source order.
  List<AcademySkillStage> get stages =>
      List.unmodifiable(tracks.expand((track) => track.stages));

  /// All units in track, stage and source order.
  List<AcademySkillUnit> get units =>
      List.unmodifiable(stages.expand((stage) => stage.units));

  /// Finds a track by its stable identifier.
  AcademySkillTrack? trackById(String id) {
    for (final track in tracks) {
      if (track.id == id) return track;
    }
    return null;
  }

  /// Finds a stage by its stable identifier.
  AcademySkillStage? stageById(String id) {
    for (final stage in stages) {
      if (stage.id == id) return stage;
    }
    return null;
  }

  /// Finds a unit by its stable identifier.
  AcademySkillUnit? unitById(String id) {
    for (final unit in units) {
      if (unit.id == id) return unit;
    }
    return null;
  }

  /// Finds a special seminar by its stable identifier.
  AcademySkillSeminar? seminarById(String id) {
    for (final seminar in specialSeminars) {
      if (seminar.id == id) return seminar;
    }
    return null;
  }

  /// Returns a deep copy of the complete source document, including future fields.
  Map<String, Object?> toJson() => copyJsonObject(_rawJson);
}

/// Alias for [AcademySkillStage] used by progression services.
typedef AcademyStage = AcademySkillStage;

/// One ordered track in the skill tree.
final class AcademySkillTrack {
  AcademySkillTrack._({
    required this.id,
    required this.slug,
    required this.title,
    required this.shopDomain,
    required this.isMvpCore,
    required List<AcademySkillStage> stages,
  }) : stages = List.unmodifiable(stages);

  /// Stable track identifier.
  final String id;

  /// Stable machine-readable slug.
  final String slug;

  /// Source title metadata.
  final String title;

  /// Linked shop domain identifier.
  final String shopDomain;

  /// Whether this track is part of the MVP core curriculum.
  final bool isMvpCore;

  /// Ordered stages in this track.
  final List<AcademySkillStage> stages;
}

/// One ordered stage within a track.
final class AcademySkillStage {
  AcademySkillStage._({
    required this.id,
    required this.tier,
    required this.tierLabel,
    required List<String> prerequisiteStageIds,
    required List<AcademySkillUnit> units,
  }) : prerequisiteStageIds = List.unmodifiable(prerequisiteStageIds),
       units = List.unmodifiable(units);

  /// Stable stage identifier.
  final String id;

  /// Difficulty tier number (1..3).
  final int tier;

  /// Human-readable source tier label.
  final String tierLabel;

  /// Stage identifiers that must be completed before this stage unlocks.
  final List<String> prerequisiteStageIds;

  /// Learning units in this stage.
  final List<AcademySkillUnit> units;
}

/// One learning unit in a skill-tree stage.
final class AcademySkillUnit {
  AcademySkillUnit._({
    required this.id,
    required this.title,
    required List<String> unlocksCategories,
  }) : unlocksCategories = List.unmodifiable(unlocksCategories);

  /// Stable unit identifier used by product unlock references.
  final String id;

  /// Source unit title metadata.
  final String title;

  /// Category identifiers unlocked when this unit is completed.
  final List<String> unlocksCategories;
}

/// Metadata for one optional special seminar.
final class AcademySkillSeminar {
  AcademySkillSeminar._({
    required this.id,
    required this.title,
    required this.unitsCount,
    required this.recommendedPrerequisite,
    required List<String> unlocksCategories,
  }) : unlocksCategories = List.unmodifiable(unlocksCategories);

  /// Stable seminar identifier.
  final String id;

  /// Source seminar title metadata.
  final String title;

  /// Number of seminar units specified by the source metadata.
  final int unitsCount;

  /// Optional recommended prerequisite stage identifier.
  final String? recommendedPrerequisite;

  /// Category identifiers unlocked when this seminar is completed.
  final List<String> unlocksCategories;
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid skill-tree field: $key.');
  }
  return value;
}

String _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  return value is String ? value : '';
}

bool _optionalBool(Map<String, Object?> json, String key) {
  final value = json[key];
  return value is bool && value;
}

int _optionalPositiveInt(
  Map<String, Object?> json,
  String key, {
  required int fallback,
}) {
  final value = json[key];
  return value is int && value > 0 ? value : fallback;
}

List<String> _optionalStringList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return const [];
  return readJsonStringArray(value, 'skill-tree $key');
}
