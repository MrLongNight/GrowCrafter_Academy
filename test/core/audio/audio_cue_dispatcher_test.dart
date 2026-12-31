import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/core/audio/audio_cue_dispatcher.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';

final class _FakeAudioBackend implements AudioBackend {
  final played = <String>[];

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    played.add(assetPath);
  }

  @override
  Future<void> playMusic(String assetPath, double volume) async {}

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

AudioCue _toAudioCue(AudioCueTarget target) => switch (target) {
  AudioCueTarget.plantSeed => AudioCue.plantSeed,
  AudioCueTarget.waterSplash => AudioCue.waterSplash,
  AudioCueTarget.fanSwitch => AudioCue.fanSwitch,
  AudioCueTarget.uiConfirm => AudioCue.uiConfirm,
  AudioCueTarget.uiError => AudioCue.uiError,
  AudioCueTarget.levelUp => AudioCue.levelUp,
};

void main() {
  const plantAsset = 'game_assets/runtime/audio/sfx/plant_seed_oneshot.ogg';

  test('dispatches an explicitly approved routed cue', () async {
    final backend = _FakeAudioBackend();
    final audio = AudioService(backend: backend, availableAssets: {plantAsset});
    final dispatcher = AudioCueDispatcher(
      onPlayCue: (target) => audio.play(_toAudioCue(target)),
      approvedCueIds: {'s04.seed.plant'},
    );

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.plant,
    );

    expect(played, isTrue);
    expect(backend.played, [plantAsset]);
    audio.dispose();
  });

  test('copies the approved allowlist at construction time', () async {
    final backend = _FakeAudioBackend();
    final audio = AudioService(backend: backend, availableAssets: {plantAsset});
    final approvedCueIds = <String>{'s04.seed.plant'};
    final dispatcher = AudioCueDispatcher(
      onPlayCue: (target) => audio.play(_toAudioCue(target)),
      approvedCueIds: approvedCueIds,
    );
    approvedCueIds.clear();

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.plant,
    );

    expect(played, isTrue);
    expect(backend.played, [plantAsset]);
    await audio.dispose();
  });

  test('keeps pending approval cues silent when not allowlisted', () async {
    final backend = _FakeAudioBackend();
    final audio = AudioService(backend: backend, availableAssets: {plantAsset});
    final dispatcher = AudioCueDispatcher(
      onPlayCue: (target) => audio.play(_toAudioCue(target)),
      approvedCueIds: const {},
    );

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.plant,
    );

    expect(played, isFalse);
    expect(backend.played, isEmpty);
    audio.dispose();
  });

  test('does not substitute audio for unmapped scene actions', () async {
    final backend = _FakeAudioBackend();
    final audio = AudioService(backend: backend, availableAssets: {plantAsset});
    final dispatcher = AudioCueDispatcher(
      onPlayCue: (target) => audio.play(_toAudioCue(target)),
      approvedCueIds: {'s04.seed.plant'},
    );

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.harvest,
    );

    expect(played, isFalse);
    expect(backend.played, isEmpty);
    audio.dispose();
  });

  test(
    'does not play routed IDs without an explicit runtime mapping',
    () async {
      final backend = _FakeAudioBackend();
      final audio = AudioService(
        backend: backend,
        availableAssets: {plantAsset},
      );
      final dispatcher = AudioCueDispatcher(
        onPlayCue: (target) => audio.play(_toAudioCue(target)),
        approvedCueIds: {'s01.shop.transaction'},
      );

      final played = await dispatcher.dispatch(
        sceneFolderName: SceneId.s01Growshop.folderName,
        action: SceneAudioAction.purchase,
      );

      expect(played, isFalse);
      expect(backend.played, isEmpty);
      audio.dispose();
    },
  );
}
