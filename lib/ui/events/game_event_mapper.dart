import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';

/// Converts a typed core event into the active locale's ARB message.
String localizeGameEvent(AppLocalizations localizations, GameEvent event) {
  return switch (event) {
    PlantStageChanged(:final fromStageIndex, :final toStageIndex) =>
      localizations.game_event_plant_stage_changed(
        fromStageIndex,
        toStageIndex,
      ),
    PlantDied(:final cause) => localizations.game_event_plant_died(
      _localizeDeathCause(localizations, cause),
    ),
    HarvestReady(:final dryWeightGrams, :final qualityScore) =>
      localizations.game_event_harvest_ready(dryWeightGrams, qualityScore),
    SaveRecovered() => localizations.game_event_save_recovered,
    SaveFailed() => localizations.game_event_save_failed,
    BoostExpired() => localizations.game_event_boost_expired,
    ClockMovedBackwards() => localizations.game_event_clock_moved_backwards,
    CatchUpCapped() => localizations.game_event_catch_up_capped,
    GrowModeUnlocked() => localizations.game_event_grow_mode_unlocked,
    GrowTentOpened() => localizations.tent_zip_opening,
    CourseCompleted() => localizations.game_event_course_completed,
    EquipmentPurchased() => localizations.game_event_equipment_purchased,
    SeedPlanted() => localizations.game_event_seed_planted,
    PlantCarePerformed() => localizations.game_event_plant_care_performed,
    OfflineSummary(
      :final realTime,
      :final simulatedTime,
      :final coinsEarned,
      :final phaseChanges,
      :final warnings,
      :final deaths,
    ) =>
      localizations.game_event_offline_summary(
        realTime.inMinutes,
        simulatedTime.inMinutes,
        coinsEarned,
        phaseChanges,
        warnings.length,
        deaths.length,
      ),
    SurplusDisposed(:final disposedGrams, :final remainingGrams) =>
      localizations.game_event_surplus_disposed(disposedGrams, remainingGrams),
    SaveRestoreWarning(:final reason) => switch (reason) {
      SaveRestoreWarningReason.createdAtInFuture =>
        localizations.game_event_save_restore_warning_created_at_future,
      SaveRestoreWarningReason.lastSeenInFuture =>
        localizations.game_event_save_restore_warning_last_seen_future,
      SaveRestoreWarningReason.lastSeenBeforeCreation =>
        localizations.game_event_save_restore_warning_invalid_order,
    },
  };
}

String _localizeDeathCause(
  AppLocalizations localizations,
  PlantDeathCause cause,
) {
  return switch (cause) {
    PlantDeathCause.neglect => localizations.game_event_death_cause_neglect,
    PlantDeathCause.rootRot => localizations.game_event_death_cause_root_rot,
    PlantDeathCause.nutrientBurn =>
      localizations.game_event_death_cause_nutrient_burn,
    PlantDeathCause.mold => localizations.game_event_death_cause_mold,
    PlantDeathCause.heat => localizations.game_event_death_cause_heat,
    PlantDeathCause.cold => localizations.game_event_death_cause_cold,
    PlantDeathCause.other => localizations.game_event_death_cause_other,
  };
}
