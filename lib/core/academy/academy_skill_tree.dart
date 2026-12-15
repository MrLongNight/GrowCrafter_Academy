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
      final stages = <AcademySkillStage>[];
      for (final rawStage in rawStages) {
        final stageJson = readJsonObject(rawStage, 'skill-tree stage');
        final stageId = _requiredString(stageJson, 'stage_id');
        if (!stageIds.add(stageId)) {
          throw FormatException('Duplicate skill-tree stage ID: $stageId.');
        }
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
          units.add(AcademySkillUnit._(unitId));
        }
        stages.add(AcademySkillStage._(stageId, units));
      }
      tracks.add(AcademySkillTrack._(trackId, stages));
    }

    final seminars = <AcademySkillSeminar>[];
    final seminarIds = <String>{};
    for (final rawSeminar in rawSeminars) {
      final seminarJson = readJsonObject(rawSeminar, 'special seminar');
      final seminarId = _requiredString(seminarJson, 'seminar_id');
      final unitsCount = seminarJson['units_count'];
      if (!seminarIds.add(seminarId) ||
          unitsCount is! int ||
          unitsCount <= 0) {
        throw FormatException('Invalid or duplicate seminar: $seminarId.');
      }
      seminars.add(AcademySkillSeminar._(seminarId, unitsCount));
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
  List<AcademySkillStage> get stages => List.unmodifiable(
    tracks.expand((track) => track.stages),
  );

  /// All units in track, stage and source order.
  List<AcademySkillUnit> get units => List.unmodifiable(
    stages.expand((stage) => stage.units),
  );

  /// Finds a unit by its stable identifier.
  AcademySkillUnit? unitById(String id) {
    for (final unit in units) {
      if (unit.id == id) return unit;
    }
    return null;
  }

  /// Returns a deep copy of the complete source document, including future fields.
  Map<String, Object?> toJson() => copyJsonObject(_rawJson);
}

/// One ordered track in the skill tree.
final class AcademySkillTrack {
  AcademySkillTrack._(this.id, List<AcademySkillStage> stages)
    : stages = List.unmodifiable(stages);

  /// Stable track identifier.
  final String id;

  /// Ordered stages in this track.
  final List<AcademySkillStage> stages;
}

/// One ordered stage within a track.
final class AcademySkillStage {
  AcademySkillStage._(this.id, List<AcademySkillUnit> units)
    : units = List.unmodifiable(units);

  /// Stable stage identifier.
  final String id;

  /// Learning units in this stage.
  final List<AcademySkillUnit> units;
}

/// One learning unit in a skill-tree stage.
final class AcademySkillUnit {
  const AcademySkillUnit._(this.id);

  /// Stable unit identifier used by product unlock references.
  final String id;
}

/// Metadata for one optional special seminar.
final class AcademySkillSeminar {
  const AcademySkillSeminar._(this.id, this.unitsCount);

  /// Stable seminar identifier.
  final String id;

  /// Number of seminar units specified by the source metadata.
  final int unitsCount;
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid skill-tree field: $key.');
  }
  return value;
}
