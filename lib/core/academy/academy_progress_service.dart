import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

/// Immutable transition output from [AcademyProgressService].
final class AcademyTransition {
  /// Creates a transition result.
  const AcademyTransition({
    required this.progress,
    required this.changed,
    this.events = const [],
  });

  /// Updated Academy progression state.
  final AcademyProgressState progress;

  /// Whether state actually changed.
  final bool changed;

  /// Typed domain events emitted during the transition.
  final List<GameEvent> events;
}

/// Evaluates `AcademySkillTree` progression, stage prerequisites, and OR unlocks.
///
/// Implements `D-061` (OR semantics on `unlock_any_of`) and `D-062` (MVP core
/// tracks `T1`, `T8`, `T9` unlock Grow Mode once their Tier-1 stages finish).
abstract final class AcademyProgressService {
  /// Returns tracks explicitly marked `is_mvp_core: true` (`T1`, `T8`, `T9`).
  static List<AcademySkillTrack> mvpCoreTracks(AcademySkillTree tree) =>
      List<AcademySkillTrack>.unmodifiable(
        tree.tracks.where((track) => track.isMvpCore),
      );

  /// Returns Tier-1 stage IDs required across all MVP core tracks.
  static Set<String> mvpCoreEntryStageIds(AcademySkillTree tree) =>
      Set<String>.unmodifiable({
        for (final track in mvpCoreTracks(tree))
          for (final stage in track.stages)
            if (stage.tier == 1) stage.id,
      });

  /// Whether [product] is unlocked by [progress] using OR semantics (`D-061`).
  static bool isProductUnlocked(
    ProductCatalogProduct product,
    AcademyProgressState progress,
  ) => product.isUnlockedBy(progress.completedUnlockIds);

  /// Whether every prerequisite stage of [stage] has been completed.
  static bool isStageUnlocked(
    AcademySkillStage stage,
    AcademyProgressState progress,
  ) => stage.prerequisiteStageIds.every(progress.completedStageIds.contains);

  /// Marks one base section as understood (`unitId::sectionId`).
  static AcademyProgressState markSectionUnderstood({
    required AcademyProgressState progress,
    required String unitId,
    required String sectionId,
  }) {
    final key = '$unitId::$sectionId';
    if (progress.understoodSectionKeys.contains(key)) return progress;
    return progress.copyWith(
      understoodSectionKeys: {...progress.understoodSectionKeys, key},
    );
  }

  /// Completes a skill-tree unit when exam/reading requirements are met.
  static AcademyTransition completeUnit({
    required AcademySkillTree tree,
    required String unitId,
    required AcademyProgressState progress,
    required bool examsEnabled,
    required bool examPassed,
    required bool allBaseSectionsUnderstood,
  }) {
    final unit = tree.unitById(unitId);
    if (unit == null) {
      throw ArgumentError.value(unitId, 'unitId', 'Unknown skill-tree unit.');
    }
    final eligible = examsEnabled ? examPassed : allBaseSectionsUnderstood;
    if (!eligible) {
      return AcademyTransition(progress: progress, changed: false);
    }
    final alreadyDone = progress.completedUnitIds.contains(unitId);
    final nextCategories = {
      ...progress.unlockedCategories,
      ...unit.unlocksCategories,
    };
    if (alreadyDone &&
        nextCategories.length == progress.unlockedCategories.length) {
      return AcademyTransition(progress: progress, changed: false);
    }
    return AcademyTransition(
      progress: progress.copyWith(
        completedUnitIds: {...progress.completedUnitIds, unitId},
        unlockedCategories: nextCategories,
      ),
      changed: true,
    );
  }

  /// Completes a stage once prerequisites, all its units, and exam rules pass.
  static AcademyTransition completeStage({
    required AcademySkillTree tree,
    required String stageId,
    required AcademyProgressState progress,
    required bool examsEnabled,
    required bool examPassed,
  }) {
    final stage = tree.stageById(stageId);
    if (stage == null) {
      throw ArgumentError.value(
        stageId,
        'stageId',
        'Unknown skill-tree stage.',
      );
    }
    if (!isStageUnlocked(stage, progress)) {
      return AcademyTransition(progress: progress, changed: false);
    }
    final allUnitsDone = stage.units.every(
      (unit) => progress.completedUnitIds.contains(unit.id),
    );
    final eligible = allUnitsDone && (!examsEnabled || examPassed);
    if (!eligible) {
      return AcademyTransition(progress: progress, changed: false);
    }
    final nextStages = {...progress.completedStageIds, stageId};
    final entryStages = mvpCoreEntryStageIds(tree);
    final shouldUnlockGrowMode =
        entryStages.isNotEmpty && entryStages.every(nextStages.contains);
    final newlyUnlockedGrow =
        shouldUnlockGrowMode && !progress.growModeUnlocked;
    final alreadyStageDone = progress.completedStageIds.contains(stageId);
    if (alreadyStageDone && !newlyUnlockedGrow) {
      return AcademyTransition(progress: progress, changed: false);
    }
    return AcademyTransition(
      progress: progress.copyWith(
        completedStageIds: nextStages,
        growModeUnlocked: progress.growModeUnlocked || shouldUnlockGrowMode,
      ),
      changed: true,
      events: newlyUnlockedGrow ? const [GrowModeUnlocked()] : const [],
    );
  }

  /// Debug/playtest helper unlocking all MVP Tier-1 units, stages & Grow Mode.
  static AcademyTransition unlockMvpCoreEntry({
    required AcademySkillTree tree,
    required AcademyProgressState progress,
  }) {
    final nextUnits = {...progress.completedUnitIds};
    final nextStages = {...progress.completedStageIds};
    final nextCategories = {...progress.unlockedCategories};
    for (final track in mvpCoreTracks(tree)) {
      for (final stage in track.stages.where((s) => s.tier == 1)) {
        nextStages.add(stage.id);
        for (final unit in stage.units) {
          nextUnits.add(unit.id);
          nextCategories.addAll(unit.unlocksCategories);
        }
      }
    }
    final newlyUnlockedGrow = !progress.growModeUnlocked;
    return AcademyTransition(
      progress: progress.copyWith(
        completedUnitIds: nextUnits,
        completedStageIds: nextStages,
        unlockedCategories: nextCategories,
        growModeUnlocked: true,
      ),
      changed: true,
      events: newlyUnlockedGrow ? const [GrowModeUnlocked()] : const [],
    );
  }
}
