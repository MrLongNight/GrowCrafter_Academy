import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';

final class _Fake implements AudioBackend {
  final played = <(String, double)>[];
  @override
  Future<void> playSfx(String path, double volume) async => played.add((path, volume));
  @override
  Future<void> playMusic(String path, double volume) async {}
  @override
  Future<void> setMusicVolume(double volume) async {}
  @override
  Future<void> pauseMusic() async {}
  @override
  Future<void> resumeMusic() async {}
  @override
  Future<void> stopMusic() async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  test('rotates the two licensed wood footsteps', () async {
    final fake = _Fake();
    const first = 'game_assets/runtime/audio/sfx/footstep_wood_006_oneshot.ogg';
    const second = 'game_assets/runtime/audio/sfx/footstep_wood_007_oneshot.ogg';
    final service = AudioService(backend: fake, availableAssets: {first, second});
    await service.play(AudioCue.footstepWood);
    await service.play(AudioCue.footstepWood);
    expect(fake.played.map((entry) => entry.$1), [first, second]);
    service.dispose();
  });

  test('resolves only cues currently triggered by MVP code', () {
    final assets = AudioCue.values.expand((cue) => cue.candidatePaths).toSet();
    final service = AudioService(backend: _Fake(), availableAssets: assets);
    for (final cue in AudioCue.values) {
      expect(service.resolveCuePath(cue), isNotNull, reason: cue.name);
    }
    expect(AudioCue.values, hasLength(10));
    service.dispose();
  });

  test('missing candidate cues are skipped safely', () async {
    final fake = _Fake();
    final service = AudioService(backend: fake, availableAssets: const {});
    await service.play(AudioCue.tentZipOpen);
    expect(fake.played, isEmpty);
    service.dispose();
  });
}
