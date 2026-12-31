import '../../core/audio/audio_service.dart';

/// Defensive OGG playback coordinator backed by an injected platform adapter.
final class OggAudioService implements AudioService {
  OggAudioService(this._backend);

  final AudioBackend _backend;
  final Map<AudioChannel, double> _volumes = {
    for (final channel in AudioChannel.values) channel: 1,
  };
  final Set<AudioChannel> _muted = {};
  bool _hasFocus = false;
  bool _paused = false;
  bool _disposed = false;

  @override
  Future<bool> play(
    String assetPath, {
    required AudioChannel channel,
    bool loop = false,
  }) async {
    if (_disposed || _paused || assetPath.trim().isEmpty) return false;
    try {
      if (!_hasFocus) {
        _hasFocus = await _backend.requestFocus();
        if (!_hasFocus) return false;
      }
      await _backend.setVolume(
        channel,
        _muted.contains(channel) ? 0 : _volumes[channel]!,
      );
      return await _backend.play(assetPath, channel: channel, loop: loop);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop(AudioChannel channel) async {
    if (_disposed) return;
    try {
      await _backend.stop(channel);
    } catch (_) {}
  }

  @override
  Future<void> setVolume(AudioChannel channel, double volume) async {
    if (!volume.isFinite || volume < 0 || volume > 1) {
      throw ArgumentError.value(volume, 'volume', 'must be between 0 and 1');
    }
    if (_disposed) return;
    _volumes[channel] = volume;
    try {
      await _backend.setVolume(channel, _muted.contains(channel) ? 0 : volume);
    } catch (_) {}
  }

  @override
  Future<double> volume(AudioChannel channel) async => _volumes[channel]!;

  @override
  Future<void> setMuted(AudioChannel channel, bool muted) async {
    if (_disposed) return;
    if (muted) {
      _muted.add(channel);
    } else {
      _muted.remove(channel);
    }
    try {
      await _backend.setVolume(channel, muted ? 0 : _volumes[channel]!);
    } catch (_) {}
  }

  @override
  Future<bool> isMuted(AudioChannel channel) async => _muted.contains(channel);

  @override
  Future<void> onAppPaused() async {
    if (_disposed || _paused) return;
    _paused = true;
    try {
      await _backend.pause();
    } catch (_) {}
    if (_hasFocus) {
      try {
        await _backend.releaseFocus();
      } catch (_) {}
      _hasFocus = false;
    }
  }

  @override
  Future<void> onAppResumed() async {
    if (_disposed || !_paused) return;
    _paused = false;
    try {
      await _backend.resume();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await onAppPaused();
    _disposed = true;
  }
}
