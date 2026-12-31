import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/audio/audio_service.dart';
import 'package:growcrafter_academy/data/audio/ogg_audio_service.dart';

final class FakeAudioBackend implements AudioBackend {
  final played = <String>[];
  final volumes = <AudioChannel, double>{};
  bool assetAvailable = true;
  bool focusAvailable = true;
  bool throwOnPlay = false;
  int pauses = 0, resumes = 0, focusRequests = 0, focusReleases = 0;

  @override
  Future<bool> play(
    String assetPath, {
    required AudioChannel channel,
    required bool loop,
  }) async {
    if (throwOnPlay) throw StateError('backend failure');
    if (!assetAvailable) return false;
    played.add(assetPath);
    return true;
  }

  @override
  Future<void> stop(AudioChannel channel) async {}
  @override
  Future<void> setVolume(AudioChannel channel, double volume) async {
    volumes[channel] = volume;
  }

  @override
  Future<bool> requestFocus() async {
    focusRequests++;
    return focusAvailable;
  }

  @override
  Future<void> releaseFocus() async {
    focusReleases++;
  }

  @override
  Future<void> pause() async {
    pauses++;
  }

  @override
  Future<void> resume() async {
    resumes++;
  }
}

void main() {
  group('OggAudioService', () {
    late FakeAudioBackend backend;
    late OggAudioService service;
    setUp(() {
      backend = FakeAudioBackend();
      service = OggAudioService(backend);
    });

    test('plays through requested channel after focus', () async {
      expect(
        await service.play(
          'audio/music/theme.ogg',
          channel: AudioChannel.music,
          loop: true,
        ),
        isTrue,
      );
      expect(backend.played, ['audio/music/theme.ogg']);
      expect(backend.focusRequests, 1);
    });
    test('missing OGG returns false without throwing', () async {
      backend.assetAvailable = false;
      expect(
        await service.play('audio/sfx/missing.ogg', channel: AudioChannel.sfx),
        isFalse,
      );
    });
    test('backend errors use safe fallback', () async {
      backend.throwOnPlay = true;
      expect(
        await service.play('audio/sfx/fail.ogg', channel: AudioChannel.sfx),
        isFalse,
      );
    });
    test('volume and mute are isolated by channel', () async {
      await service.setVolume(AudioChannel.music, 0.4);
      await service.setMuted(AudioChannel.sfx, true);
      expect(await service.volume(AudioChannel.music), 0.4);
      expect(await service.isMuted(AudioChannel.sfx), isTrue);
      expect(backend.volumes[AudioChannel.sfx], 0);
    });
    test('pause releases focus; resume permits later playback', () async {
      await service.play(
        'audio/ambience/room.ogg',
        channel: AudioChannel.ambience,
      );
      await service.onAppPaused();
      expect(backend.pauses, 1);
      expect(backend.focusReleases, 1);
      expect(
        await service.play(
          'audio/ambience/room.ogg',
          channel: AudioChannel.ambience,
        ),
        isFalse,
      );
      await service.onAppResumed();
      expect(backend.resumes, 1);
      expect(
        await service.play(
          'audio/ambience/room.ogg',
          channel: AudioChannel.ambience,
        ),
        isTrue,
      );
    });
    test('focus denial prevents playback', () async {
      backend.focusAvailable = false;
      expect(
        await service.play(
          'audio/music/theme.ogg',
          channel: AudioChannel.music,
        ),
        isFalse,
      );
      expect(backend.played, isEmpty);
    });
    test('dispose is idempotent and disables playback', () async {
      await service.dispose();
      await service.dispose();
      expect(
        await service.play(
          'audio/music/theme.ogg',
          channel: AudioChannel.music,
        ),
        isFalse,
      );
    });
  });
}
