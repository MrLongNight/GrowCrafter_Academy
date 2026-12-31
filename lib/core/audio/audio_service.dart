// coverage: declaration-only
/// Platform-independent audio controls used by the application core.
///
/// This file intentionally has no Flutter or dart:io dependencies.
enum AudioChannel { music, sfx, ambience }

/// Minimal playback port implemented by the platform audio adapter.
abstract interface class AudioBackend {
  /// Starts an asset and returns false when the asset is unavailable.
  Future<bool> play(
    String assetPath, {
    required AudioChannel channel,
    required bool loop,
  });
  Future<void> stop(AudioChannel channel);
  Future<void> setVolume(AudioChannel channel, double volume);
  Future<bool> requestFocus();
  Future<void> releaseFocus();
  Future<void> pause();
  Future<void> resume();
}

/// Application-facing audio service contract.
abstract interface class AudioService {
  Future<bool> play(
    String assetPath, {
    required AudioChannel channel,
    bool loop = false,
  });
  Future<void> stop(AudioChannel channel);
  Future<void> setVolume(AudioChannel channel, double volume);
  Future<double> volume(AudioChannel channel);
  Future<void> setMuted(AudioChannel channel, bool muted);
  Future<bool> isMuted(AudioChannel channel);
  Future<void> onAppPaused();
  Future<void> onAppResumed();
  Future<void> dispose();
}
