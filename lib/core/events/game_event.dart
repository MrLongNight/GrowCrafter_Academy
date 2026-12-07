/// Base type for typed game events consumed by the application layer.
sealed class GameEvent {
  /// Creates a game event.
  const new();
}

/// Emitted when a corrupted primary save is recovered from its backup.
final class SaveRecovered extends GameEvent {
  /// Creates a save-recovery event.
  const new();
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
  const new({required this.reason});

  /// Typed reason for the warning.
  final SaveRestoreWarningReason reason;
}
