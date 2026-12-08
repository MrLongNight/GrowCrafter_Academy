/// Stable localization keys for typed game events.
enum GameEventMessageKey {
  plantStageChanged,
  plantDied,
  harvestReady,
  saveRecovered,
  offlineSummary,
  surplusDisposed,
  saveRestoreWarning,
}

/// Presentation severity for a game event.
enum GameEventSeverity { info, success, warning, error }

/// Causes that can end a plant's life in the simulation.
enum PlantDeathCause { neglect, rootRot, nutrientBurn, mold, heat, other }

/// Base type for deterministic, localized game events.
sealed class GameEvent {
  /// Creates an event with a localization key and presentation metadata.
  const new({
    required this.messageKey,
    required this.severity,
    this.learnLinkId,
  });

  /// Stable key mapped to a localized ARB message by the UI.
  final GameEventMessageKey messageKey;

  /// Visual severity used by the event presentation layer.
  final GameEventSeverity severity;

  /// Optional learning-content identifier.
  final String? learnLinkId;

  /// Typed event parameters exposed for diagnostics and UI mapping.
  Map<String, Object?> get parameters;
}

/// Emitted when a plant advances to another growth stage.
final class PlantStageChanged extends GameEvent {
  /// Creates a plant-stage event.
  const new({
    required this.fromStageIndex,
    required this.toStageIndex,
    String? learnLinkId,
  }) : super(
         messageKey: GameEventMessageKey.plantStageChanged,
         severity: GameEventSeverity.info,
         learnLinkId: learnLinkId,
       );

  /// Previous stage index.
  final int fromStageIndex;

  /// New stage index.
  final int toStageIndex;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'fromStageIndex': fromStageIndex,
    'toStageIndex': toStageIndex,
  });
}

/// Emitted when a plant dies.
final class PlantDied extends GameEvent {
  /// Creates a plant-death event.
  const new({required this.cause, String? learnLinkId})
    : super(
        messageKey: GameEventMessageKey.plantDied,
        severity: GameEventSeverity.error,
        learnLinkId: learnLinkId,
      );

  /// Typed cause of death.
  final PlantDeathCause cause;

  @override
  Map<String, Object?> get parameters =>
      Map<String, Object?>.unmodifiable({'cause': cause});
}

/// Emitted when a harvest becomes ready.
final class HarvestReady extends GameEvent {
  /// Creates a harvest-ready event.
  const new({
    required this.dryWeightGrams,
    required this.qualityScore,
    String? learnLinkId,
  }) : super(
         messageKey: GameEventMessageKey.harvestReady,
         severity: GameEventSeverity.success,
         learnLinkId: learnLinkId,
       );

  /// Dry harvest weight in grams.
  final double dryWeightGrams;

  /// Quality score from 0 to 100.
  final int qualityScore;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'dryWeightGrams': dryWeightGrams,
    'qualityScore': qualityScore,
  });
}

/// Emitted when a corrupted or missing primary save is recovered.
final class SaveRecovered extends GameEvent {
  /// Creates a save-recovery event.
  const new()
    : super(
        messageKey: GameEventMessageKey.saveRecovered,
        severity: GameEventSeverity.warning,
      );

  @override
  Map<String, Object?> get parameters => const {};
}

/// Emitted after offline simulation has been applied.
final class OfflineSummary extends GameEvent {
  /// Creates an offline summary event.
  const new({
    required this.realTime,
    required this.simulatedTime,
    required this.coinsEarned,
    required this.phaseChanges,
    String? learnLinkId,
  }) : super(
         messageKey: GameEventMessageKey.offlineSummary,
         severity: GameEventSeverity.info,
         learnLinkId: learnLinkId,
       );

  /// Real time elapsed while the app was inactive.
  final Duration realTime;

  /// Simulated time advanced while the app was inactive.
  final Duration simulatedTime;

  /// Coins earned while offline.
  final int coinsEarned;

  /// Number of plant stage changes while offline.
  final int phaseChanges;

  @override
  Map<String, Object?> get parameters => Map<String, Object?>.unmodifiable({
    'realMinutes': realTime.inMinutes,
    'simulatedMinutes': simulatedTime.inMinutes,
    'coinsEarned': coinsEarned,
    'phaseChanges': phaseChanges,
  });
}

/// Emitted when surplus is disposed of.
final class SurplusDisposed extends GameEvent {
  /// Creates a surplus-disposal event.
  const new({
    required this.disposedGrams,
    required this.remainingGrams,
    String? learnLinkId,
  }) : super(
         messageKey: GameEventMessageKey.surplusDisposed,
         severity: GameEventSeverity.info,
         learnLinkId: learnLinkId,
       );

  /// Amount disposed of in grams.
  final double disposedGrams;

  /// Amount remaining in storage in grams.
  final double remainingGrams;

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
  const new({required this.reason})
    : super(
        messageKey: GameEventMessageKey.saveRestoreWarning,
        severity: GameEventSeverity.warning,
      );

  /// Typed reason for the warning.
  final SaveRestoreWarningReason reason;

  @override
  Map<String, Object?> get parameters =>
      Map<String, Object?>.unmodifiable({'reason': reason});
}
