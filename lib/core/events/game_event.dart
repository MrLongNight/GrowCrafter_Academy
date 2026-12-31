/// Stable localization keys for typed game events.
enum GameEventMessageKey {
  /// A plant advanced to another growth stage.
  plantStageChanged,

  /// A plant died.
  plantDied,

  /// A harvest became ready.
  harvestReady,

  /// A save was recovered from its backup.
  saveRecovered,

  /// A save attempt failed and will be retried.
  saveFailed,

  /// Offline simulation was applied.
  offlineSummary,

  /// Surplus was disposed of.
  surplusDisposed,

  /// Restored save timestamps need attention.
  saveRestoreWarning,

  /// A time boost expired.
  boostExpired,

  /// The device clock moved backwards during offline catch-up.
  clockMovedBackwards,

  /// Offline catch-up was limited by the maximum allowed duration.
  catchUpCapped,

  /// The player unlocked the grow simulation mode.
  growModeUnlocked,

  /// The player opened the grow tent.
  growTentOpened,

  /// The player completed a course part or exam.
  courseCompleted,

  /// The player purchased equipment or seeds.
  equipmentPurchased,

  /// The player planted a seed.
  seedPlanted,

  /// The player performed a care action on a plant.
  plantCarePerformed,
}

/// Presentation severity for a game event.
enum GameEventSeverity {
  /// Informational event.
  info,

  /// Positive outcome.
  success,

  /// Event requiring attention.
  warning,

  /// Negative outcome.
  error,
}

/// Causes that can end a plant's life in the simulation.
enum PlantDeathCause {
  /// The plant was neglected.
  neglect,

  /// The roots were damaged by rot.
  rootRot,

  /// Nutrient concentration caused a burn.
  nutrientBurn,

  /// The plant was lost to mold.
  mold,

  /// Excessive heat caused the death.
  heat,

  /// Excessive cold caused the death.
  cold,

  /// The cause is not classified.
  other,
}

/// Base type for deterministic, localized game events.
sealed class GameEvent {
  /// Creates an event with optional learning-content metadata.
  const new({this.learnLinkId});

  /// Optional learning-content identifier.
  final String? learnLinkId;

  /// Stable key mapped to a localized ARB message by the UI.
  GameEventMessageKey get messageKey;

  /// Visual severity used by the event presentation layer.
  GameEventSeverity get severity;

  /// Typed event parameters exposed for diagnostics and UI mapping.
  Map<String, Object?> get parameters;
}

/// Emitted when a plant advances to another growth stage.
final class PlantStageChanged extends GameEvent {
  /// Creates a plant-stage event.
  const new({
    required this.fromStageIndex,
    required this.toStageIndex,
    super.learnLinkId,
  });

  /// Previous stage index.
  final int fromStageIndex;

  /// New stage index.
  final int toStageIndex;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.plantStageChanged;

  @override
  GameEventSeverity get severity => GameEventSeverity.info;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'fromStageIndex': fromStageIndex,
    'toStageIndex': toStageIndex,
  });
}

/// Emitted when a plant dies.
final class PlantDied extends GameEvent {
  /// Creates a plant-death event.
  const new({
    required this.cause,
    this.contributingFactors = const [],
    this.plantId,
    this.timeSeconds,
    super.learnLinkId,
  });

  /// Typed cause of death.
  final PlantDeathCause cause;

  /// Stable identifiers for the contributing simulation conditions.
  final List<String> contributingFactors;

  /// Stable identifier of the plant that died, when known.
  final String? plantId;

  /// Simulation timestamp of the death, in Unix seconds, when known.
  final int? timeSeconds;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.plantDied;

  @override
  GameEventSeverity get severity => GameEventSeverity.error;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'cause': cause,
    'contributingFactors': List<String>.unmodifiable(contributingFactors),
    if (plantId != null) 'plantId': plantId,
    if (timeSeconds != null) 'timeSeconds': timeSeconds,
  });
}

/// Emitted when a harvest becomes ready.
final class HarvestReady extends GameEvent {
  /// Creates a harvest-ready event.
  const new({
    required this.dryWeightGrams,
    required this.qualityScore,
    super.learnLinkId,
  });

  /// Dry harvest weight in grams.
  final double dryWeightGrams;

  /// Quality score from 0 to 100.
  final int qualityScore;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.harvestReady;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'dryWeightGrams': dryWeightGrams,
    'qualityScore': qualityScore,
  });
}

/// Emitted when a corrupted or missing primary save is recovered.
final class SaveRecovered extends GameEvent {
  /// Creates a save-recovery event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.saveRecovered;

  @override
  GameEventSeverity get severity => GameEventSeverity.warning;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Reasons why offline simulation may have been limited or flagged.
enum CatchUpWarningReason {
  /// The supplied device time is earlier than the saved last-seen time.
  clockMovedBackwards,

  /// The elapsed time exceeded the maximum catch-up duration.
  catchUpCapped,
}

/// Emitted after offline simulation has been applied.
final class OfflineSummary extends GameEvent {
  /// Creates an offline summary event.
  const new({
    required this.realTime,
    required this.simulatedTime,
    required this.coinsEarned,
    required this.phaseChanges,
    this.warnings = const [],
    this.deaths = const [],
    super.learnLinkId,
  });

  /// Real time elapsed while the app was inactive.
  final Duration realTime;

  /// Simulated time advanced while the app was inactive.
  final Duration simulatedTime;

  /// Coins earned while offline.
  final int coinsEarned;

  /// Number of plant stage changes while offline.
  final int phaseChanges;

  /// Warnings raised while processing the offline interval.
  final List<CatchUpWarningReason> warnings;

  /// Plant death causes encountered while processing the offline interval.
  final List<PlantDeathCause> deaths;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.offlineSummary;

  @override
  GameEventSeverity get severity => GameEventSeverity.info;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'realMinutes': realTime.inMinutes,
    'simulatedMinutes': simulatedTime.inMinutes,
    'coinsEarned': coinsEarned,
    'phaseChanges': phaseChanges,
    'warnings': warnings,
    'deaths': deaths,
  });
}

/// Emitted when surplus is disposed of.
final class SurplusDisposed extends GameEvent {
  /// Creates a surplus-disposal event.
  const new({
    required this.disposedGrams,
    required this.remainingGrams,
    super.learnLinkId,
  });

  /// Amount disposed of in grams.
  final double disposedGrams;

  /// Amount remaining in storage in grams.
  final double remainingGrams;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.surplusDisposed;

  @override
  GameEventSeverity get severity => GameEventSeverity.info;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'disposedGrams': disposedGrams,
    'remainingGrams': remainingGrams,
  });
}

/// Reason a restored save's UTC timestamps appear implausible.
enum SaveRestoreWarningReason {
  /// The save creation timestamp is beyond the allowed future clock skew.
  createdAtInFuture,

  /// The last-seen timestamp is beyond the allowed future clock skew.
  lastSeenInFuture,

  /// The last-seen timestamp is earlier than the creation timestamp.
  lastSeenBeforeCreation,
}

/// Emitted when restored save timestamps need the player's attention.
final class SaveRestoreWarning extends GameEvent {
  /// Creates a timestamp warning.
  const new({required this.reason, super.learnLinkId});

  /// Typed reason for the warning.
  final SaveRestoreWarningReason reason;

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.saveRestoreWarning;

  @override
  GameEventSeverity get severity => GameEventSeverity.warning;

  @override
  Map<String, Object?> get parameters =>
      Map<String, Object?>.unmodifiable({'reason': reason});
}

/// Emitted when an active time boost expires.
final class BoostExpired extends GameEvent {
  /// Creates a boost-expired event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.boostExpired;

  @override
  GameEventSeverity get severity => GameEventSeverity.info;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the device clock is earlier than the saved timestamp.
final class ClockMovedBackwards extends GameEvent {
  /// Creates a backwards-clock warning.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.clockMovedBackwards;

  @override
  GameEventSeverity get severity => GameEventSeverity.warning;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when offline simulation is limited by the catch-up cap.
final class CatchUpCapped extends GameEvent {
  /// Creates a catch-up-cap warning.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.catchUpCapped;

  @override
  GameEventSeverity get severity => GameEventSeverity.warning;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when a scheduled save fails and will be retried.
final class SaveFailed extends GameEvent {
  /// Creates a save-failure event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.saveFailed;

  @override
  GameEventSeverity get severity => GameEventSeverity.error;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player unlocks the grow simulation mode.
final class GrowModeUnlocked extends GameEvent {
  /// Creates a grow-mode-unlocked event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.growModeUnlocked;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player opens the grow tent.
final class GrowTentOpened extends GameEvent {
  /// Creates a grow-tent-opened event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.growTentOpened;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player completes a course part or exam.
final class CourseCompleted extends GameEvent {
  /// Creates a course-completed event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.courseCompleted;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player purchases equipment or seeds.
final class EquipmentPurchased extends GameEvent {
  /// Creates an equipment-purchased event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.equipmentPurchased;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player plants a seed.
final class SeedPlanted extends GameEvent {
  /// Creates a seed-planted event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.seedPlanted;

  @override
  GameEventSeverity get severity => GameEventSeverity.success;

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted when the player performs a care action on a plant.
final class PlantCarePerformed extends GameEvent {
  /// Creates a plant-care-performed event.
  const new({super.learnLinkId});

  @override
  GameEventMessageKey get messageKey => GameEventMessageKey.plantCarePerformed;

  @override
  GameEventSeverity get severity => GameEventSeverity.info;

  @override
  Map<String, Object?> get parameters => const {};
}
