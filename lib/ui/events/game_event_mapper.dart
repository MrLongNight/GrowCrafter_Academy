import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';

/// Converts a typed core event into the active locale's ARB message.
String localizeGameEvent(AppLocalizations localizations, GameEvent event) {
  return switch (event) {
    PlantStageChanged(
      :final fromStageIndex,
      :final toStageIndex,
    ) =>
      localizations.game_event_plant_stage_changed(
        fromStageIndex,
        toStageIndex,
      ),
    PlantDied(:final cause) => localizations.game_event_plant_died(
      _localizeDeathCause(localizations, cause),
    ),
    HarvestReady(
      :final dryWeightGrams,
      :final qualityScore,
    ) =>
      localizations.game_event_harvest_ready(
        dryWeightGrams,
        qualityScore,
      ),
    SaveRecovered() => localizations.game_event_save_recovered,
    OfflineSummary(
      :final realTime,
      :final simulatedTime,
      :final coinsEarned,
      :final phaseChanges,
    ) =>
      localizations.game_event_offline_summary(
        realTime.inMinutes,
        simulatedTime.inMinutes,
        coinsEarned,
        phaseChanges,
      ),
    SurplusDisposed(
      :final disposedGrams,
      :final remainingGrams,
    ) =>
      localizations.game_event_surplus_disposed(
        disposedGrams,
        remainingGrams,
      ),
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
    PlantDeathCause.other => localizations.game_event_death_cause_other,
  };
}
