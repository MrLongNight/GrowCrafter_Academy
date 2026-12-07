/// Base type for typed game events consumed by the application layer.
sealed class GameEvent {
  /// Creates a game event.
  const GameEvent();
}

/// Emitted when a corrupted primary save is recovered from its backup.
final class SaveRecovered extends GameEvent {
  /// Creates a save-recovery event.
  const SaveRecovered();
}
