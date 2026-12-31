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
    if (tracks is! List) {
      return CurriculumProgress(
        unlockedStageIds: Set.unmodifiable(stages),
        unlockedUnitIds: Set.unmodifiable(units),
        unlockedCategories: Set.unmodifiable(categories),
      );
    }

    for (final track in tracks) {
      if (track is! Map) continue;
      final trackStages = track['stages'];
      if (trackStages is! List) continue;
      for (final stage in trackStages) {
        if (stage is! Map) continue;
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
        if (!prerequisites.every(passedStageIds.contains)) continue;

        stages.add(stageId);
        final rawUnits = stage['units'];
        if (rawUnits is! List) continue;
        for (final unit in rawUnits) {
          if (unit is! Map) continue;
          final unitId = unit['unit_id'];
          if (unitId is! String || unitId.trim().isEmpty) continue;
          units.add(unitId);
          final rawCategories = unit['unlocks_categories'];
          if (rawCategories is List) {
            categories.addAll(
              rawCategories.whereType<String>().where(
                (value) => value.isNotEmpty,
              ),
            );
          }
        }
      }
    }

    return CurriculumProgress(
      unlockedStageIds: Set.unmodifiable(stages),
      unlockedUnitIds: Set.unmodifiable(units),
      unlockedCategories: Set.unmodifiable(categories),
    );
  }
}
