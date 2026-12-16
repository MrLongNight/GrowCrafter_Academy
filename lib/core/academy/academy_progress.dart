import 'package:growcrafter_academy/core/state/json_value.dart';

/// Persisted progression for the large `AcademySkillTree` data model (`D-062`).
///
/// Stored in its own versioned save namespace (`academy`) starting with save
/// schema v9 so legacy `unlocks` records remain backward compatible.
final class AcademyProgressState {
  /// Creates an immutable Academy progression snapshot.
  AcademyProgressState({
    Set<String> completedUnitIds = const {},
    Set<String> completedStageIds = const {},
    Set<String> completedSeminarIds = const {},
    Set<String> understoodSectionKeys = const {},
    Set<String> unlockedCategories = const {},
    this.growModeUnlocked = false,
    Map<String, Object?> additionalFields = const {},
  }) : completedUnitIds = Set<String>.unmodifiable(completedUnitIds),
       completedStageIds = Set<String>.unmodifiable(completedStageIds),
       completedSeminarIds = Set<String>.unmodifiable(completedSeminarIds),
       understoodSectionKeys = Set<String>.unmodifiable(understoodSectionKeys),
       unlockedCategories = Set<String>.unmodifiable(unlockedCategories),
       additionalFields = freezeJsonObject(additionalFields);

  /// Restores progression from the save-file `'academy'` object.
  factory AcademyProgressState.fromJson(Map<String, Object?> json) {
    final growMode = json['growModeUnlocked'] ?? false;
    if (growMode is! bool) {
      throw const FormatException('Invalid academy.growModeUnlocked value.');
    }
    return AcademyProgressState(
      completedUnitIds: _readIdSet(
        json['completedUnitIds'],
        'completedUnitIds',
      ),
      completedStageIds: _readIdSet(
        json['completedStageIds'],
        'completedStageIds',
      ),
      completedSeminarIds: _readIdSet(
        json['completedSeminarIds'],
        'completedSeminarIds',
      ),
      understoodSectionKeys: _readIdSet(
        json['understoodSectionKeys'],
        'understoodSectionKeys',
      ),
      unlockedCategories: _readIdSet(
        json['unlockedCategories'],
        'unlockedCategories',
      ),
      growModeUnlocked: growMode,
      additionalFields: _unknownFields(json, const {
        'completedUnitIds',
        'completedStageIds',
        'completedSeminarIds',
        'understoodSectionKeys',
        'unlockedCategories',
        'growModeUnlocked',
      }),
    );
  }

  /// Empty initial progression for a new savegame.
  static final AcademyProgressState empty = AcademyProgressState();

  /// Completed skill-tree unit identifiers (for example, `T1_S1_U1`).
  final Set<String> completedUnitIds;

  /// Completed skill-tree stage identifiers (for example, `T1_S1`).
  final Set<String> completedStageIds;

  /// Completed special seminar identifiers (for example, `SEM_01`).
  final Set<String> completedSeminarIds;

  /// Base section keys explicitly confirmed as understood (`unitId::sectionId`).
  final Set<String> understoodSectionKeys;

  /// Skill-tree unlock category identifiers accumulated from completed units.
  final Set<String> unlockedCategories;

  /// Whether the player has unlocked Grow Mode via the MVP core stages.
  final bool growModeUnlocked;

  /// Forward-compatible unknown fields preserved across round-trips.
  final Map<String, Object?> additionalFields;

  /// All unit and seminar IDs eligible for `unlock_any_of` product checks.
  Set<String> get completedUnlockIds =>
      Set<String>.unmodifiable({...completedUnitIds, ...completedSeminarIds});

  /// Returns a copy with the supplied fields replaced.
  AcademyProgressState copyWith({
    Set<String>? completedUnitIds,
    Set<String>? completedStageIds,
    Set<String>? completedSeminarIds,
    Set<String>? understoodSectionKeys,
    Set<String>? unlockedCategories,
    bool? growModeUnlocked,
  }) => AcademyProgressState(
    completedUnitIds: completedUnitIds ?? this.completedUnitIds,
    completedStageIds: completedStageIds ?? this.completedStageIds,
    completedSeminarIds: completedSeminarIds ?? this.completedSeminarIds,
    understoodSectionKeys: understoodSectionKeys ?? this.understoodSectionKeys,
    unlockedCategories: unlockedCategories ?? this.unlockedCategories,
    growModeUnlocked: growModeUnlocked ?? this.growModeUnlocked,
    additionalFields: additionalFields,
  );

  /// Serializes this progression state deterministically.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'completedUnitIds': _sorted(completedUnitIds),
    'completedStageIds': _sorted(completedStageIds),
    'completedSeminarIds': _sorted(completedSeminarIds),
    'understoodSectionKeys': _sorted(understoodSectionKeys),
    'unlockedCategories': _sorted(unlockedCategories),
    'growModeUnlocked': growModeUnlocked,
  };
}

List<String> _sorted(Set<String> values) => values.toList()..sort();

Set<String> _readIdSet(Object? raw, String field) {
  if (raw == null) return const {};
  return readJsonStringArray(raw, 'academy.$field').toSet();
}

Map<String, Object?> _unknownFields(
  Map<String, Object?> json,
  Set<String> knownKeys,
) => <String, Object?>{
  for (final entry in json.entries)
    if (!knownKeys.contains(entry.key)) entry.key: entry.value,
};
