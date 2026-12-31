/// Resolves curriculum availability from the skill-tree document.
///
/// A stage is available when every prerequisite stage has been passed.
/// Units and shop categories are exposed only through available stages.
final class CurriculumProgress {
  /// Creates an immutable curriculum availability snapshot.
  const CurriculumProgress({
    required this.unlockedStageIds,
    required this.unlockedUnitIds,
    required this.unlockedCategories,
  });

  /// Stage IDs whose prerequisites have been satisfied.
  final Set<String> unlockedStageIds;

  /// Unit IDs contained in available stages.
  final Set<String> unlockedUnitIds;

  /// Shop categories unlocked by units in available stages.
  final Set<String> unlockedCategories;
}

/// Pure adapter for the `skill_tree.json` curriculum structure.
abstract final class CurriculumProgressResolver {
  /// Returns the available stages, units and shop categories.
  ///
  /// [passedStageIds] contains stage IDs whose exams have been passed.
  /// Unknown IDs are ignored; malformed tracks/stages/units are skipped.
  static CurriculumProgress resolve({
    required Map<String, Object?> skillTree,
    required Set<String> passedStageIds,
  }) {
    final stages = <String>{};
    final units = <String>{};
    final categories = <String>{};
    final tracks = skillTree['tracks'];
    if (tracks is! List<Object?>) {
      return CurriculumProgress(
        unlockedStageIds: Set.unmodifiable(stages),
        unlockedUnitIds: Set.unmodifiable(units),
        unlockedCategories: Set.unmodifiable(categories),
      );
    }

    final parsedStages = <_StageEntry>[];
    for (final track in tracks) {
      if (track is! Map<Object?, Object?>) continue;
      final trackStages = track['stages'];
      if (trackStages is! List<Object?>) continue;
      for (final stage in trackStages) {
        if (stage is! Map<Object?, Object?>) continue;
        final stageId = stage['stage_id'];
        if (stageId is! String || stageId.trim().isEmpty) continue;
        final rawPrerequisites = stage['prerequisite_stage_ids'];
        if (rawPrerequisites != null && rawPrerequisites is! List<Object?>) {
          continue;
        }
        final List<String> prerequisites;
        if (rawPrerequisites is List<Object?>) {
          prerequisites = rawPrerequisites.whereType<String>().toList(
            growable: false,
          );
          if (prerequisites.length != rawPrerequisites.length) {
            continue;
          }
        } else {
          prerequisites = const <String>[];
        }

        final stageUnits = <String>[];
        final stageCategories = <String>[];
        final rawUnits = stage['units'];
        if (rawUnits is List<Object?>) {
          for (final unit in rawUnits) {
            if (unit is! Map<Object?, Object?>) continue;
            final unitId = unit['unit_id'];
            if (unitId is! String || unitId.trim().isEmpty) continue;
            stageUnits.add(unitId);
            final rawCategories = unit['unlocks_categories'];
            if (rawCategories is List<Object?>) {
              stageCategories.addAll(
                rawCategories.whereType<String>().where(
                  (value) => value.isNotEmpty,
                ),
              );
            }
          }
        }

        parsedStages.add(
          _StageEntry(
            stageId: stageId,
            prerequisites: prerequisites,
            unitIds: stageUnits,
            categories: stageCategories,
          ),
        );
      }
    }

    var changed = true;
    while (changed) {
      changed = false;
      for (final entry in parsedStages) {
        if (stages.contains(entry.stageId)) continue;
        final prerequisitesMet = entry.prerequisites.every(
          (id) => stages.contains(id) && passedStageIds.contains(id),
        );
        if (!prerequisitesMet) continue;
        stages.add(entry.stageId);
        changed = true;
      }
    }

    for (final entry in parsedStages) {
      if (!stages.contains(entry.stageId)) continue;
      units.addAll(entry.unitIds);
      categories.addAll(entry.categories);
    }

    return CurriculumProgress(
      unlockedStageIds: Set.unmodifiable(stages),
      unlockedUnitIds: Set.unmodifiable(units),
      unlockedCategories: Set.unmodifiable(categories),
    );
  }
}

final class _StageEntry {
  const _StageEntry({
    required this.stageId,
    required this.prerequisites,
    required this.unitIds,
    required this.categories,
  });

  final String stageId;
  final List<String> prerequisites;
  final List<String> unitIds;
  final List<String> categories;
}
