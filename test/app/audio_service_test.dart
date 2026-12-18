import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';

final class _Fake implements AudioBackend {
  final played = <(String, double)>[];
  double? music;
  String? musicTrack;
  bool paused = false;
  bool resumed = false;
  bool stopped = false;
  bool disposed = false;

  @override
  Future<void> playSfx(String p, double v) async => played.add((p, v));

  @override
  Future<void> playMusic(String p, double v) async {
    musicTrack = p;
    music = v;
  }

  @override
  Future<void> setMusicVolume(double v) async => music = v;

  @override
  Future<void> pauseMusic() async => paused = true;

  @override
  Future<void> resumeMusic() async => resumed = true;

  @override
  Future<void> stopMusic() async => stopped = true;

  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  test(
    'rotates available footstep takes to avoid a fixed repeated step',
    () async {
      final fake = _Fake();
      final first =
          'game_assets/runtime/audio/sfx/footstep_wood_001_oneshot.ogg';
      final second =
          'game_assets/runtime/audio/sfx/footstep_wood_003_oneshot.ogg';
      final service = AudioService(
        backend: fake,
        availableAssets: {first, second},
      );

      await service.play(AudioCue.footstepWood);
      await service.play(AudioCue.footstepWood);

      expect(fake.played.map((entry) => entry.$1), [first, second]);
      service.dispose();
    },
  );

  test(
    'resolves imported Kenney footstep variants as additional candidates',
    () {
      const wood =
          'game_assets/runtime/audio/sfx/footstep_wood_006_oneshot.ogg';
      const concrete =
          'game_assets/runtime/audio/sfx/footstep_concrete_010_oneshot.ogg';
      const grass =
          'game_assets/runtime/audio/sfx/footstep_grass_008_oneshot.ogg';
      final service = AudioService(
        backend: _Fake(),
        availableAssets: {wood, concrete, grass},
      );

      expect(service.resolveCuePath(AudioCue.footstepWood), wood);
      expect(service.resolveCuePath(AudioCue.footstepConcrete), concrete);
      expect(service.resolveCuePath(AudioCue.footstepGrass), grass);
      service.dispose();
    },
  );

  test('resolves clip and exhaust fan loops by speed tier', () {
    final assets = AudioLoopCue.values.map((cue) => cue.assetPath).toSet();
    final service = AudioService(backend: _Fake(), availableAssets: assets);

    for (final cue in AudioLoopCue.values) {
      expect(service.resolveLoopCuePath(cue), cue.assetPath);
    }
    expect(
      AudioLoopCue.values.map((cue) => cue.assetPath).toSet(),
      containsAll([
        'game_assets/runtime/audio/equipment/clip_fan_low_loop.ogg',
        'game_assets/runtime/audio/equipment/clip_fan_mid_loop.ogg',
        'game_assets/runtime/audio/equipment/clip_fan_high_loop.ogg',
        'game_assets/runtime/audio/equipment/exhaust_fan_low_loop.ogg',
        'game_assets/runtime/audio/equipment/exhaust_fan_mid_loop.ogg',
        'game_assets/runtime/audio/equipment/exhaust_fan_high_loop.ogg',
      ]),
    );
    service.dispose();
  });

  test('resolves original P0 interaction cue candidates', () {
    final service = AudioService(
      backend: _Fake(),
      availableAssets: {
        'game_assets/runtime/audio/sfx/tent_zipper_open_short_oneshot.ogg',
        'game_assets/runtime/audio/sfx/tent_zipper_close_short_oneshot.ogg',
        'game_assets/runtime/audio/sfx/tent_fabric_rustle_oneshot.ogg',
        'game_assets/runtime/audio/sfx/tent_velcro_detach_oneshot.ogg',
        'game_assets/runtime/audio/sfx/tent_velcro_attach_oneshot.ogg',
        'game_assets/runtime/audio/sfx/clip_fan_start_oneshot.ogg',
        'game_assets/runtime/audio/sfx/exhaust_fan_transition_up_oneshot.ogg',
        'game_assets/runtime/audio/sfx/water_pour_segment_02_oneshot.ogg',
        'game_assets/runtime/audio/sfx/controller_relay_oneshot.ogg',
        'game_assets/runtime/audio/sfx/controller_warning_beep_oneshot.ogg',
        'game_assets/runtime/audio/sfx/pruning_shear_snip_02_oneshot.ogg',
        'game_assets/runtime/audio/sfx/fertilizer_dose_oneshot.ogg',
      },
    );

    expect(
      service.resolveCuePath(AudioCue.tentZipOpen),
      'game_assets/runtime/audio/sfx/tent_zipper_open_short_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.tentZipClose),
      'game_assets/runtime/audio/sfx/tent_zipper_close_short_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.tentFabricRustle),
      'game_assets/runtime/audio/sfx/tent_fabric_rustle_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.tentVelcroDetach),
      'game_assets/runtime/audio/sfx/tent_velcro_detach_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.tentVelcroAttach),
      'game_assets/runtime/audio/sfx/tent_velcro_attach_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.clipFanStart),
      'game_assets/runtime/audio/sfx/clip_fan_start_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.exhaustFanTransitionUp),
      'game_assets/runtime/audio/sfx/exhaust_fan_transition_up_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.waterPourSegment),
      'game_assets/runtime/audio/sfx/water_pour_segment_02_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.controllerRelay),
      'game_assets/runtime/audio/sfx/controller_relay_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.controllerWarningBeep),
      'game_assets/runtime/audio/sfx/controller_warning_beep_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.harvestSnip),
      'game_assets/runtime/audio/sfx/pruning_shear_snip_02_oneshot.ogg',
    );
    expect(
      service.resolveCuePath(AudioCue.fertilizerPour),
      'game_assets/runtime/audio/sfx/fertilizer_dose_oneshot.ogg',
    );
    service.dispose();
  });

  test(
    'uses the short water splash cue rather than the long water pour',
    () async {
      final fake = _Fake();
      final shortSplash =
          'game_assets/runtime/audio/sfx/water_splash_oneshot.ogg';
      final service = AudioService(
        backend: fake,
        availableAssets: {
          shortSplash,
          'game_assets/runtime/audio/sfx/water_pour_oneshot.ogg',
        },
      );

      await service.play(AudioCue.waterSplash);

      expect(fake.played.single.$1, shortSplash);
      service.dispose();
    },
  );

  test('resolves dedicated plant and harvest interaction cues', () {
    const plant = 'game_assets/runtime/audio/sfx/plant_seed_oneshot.ogg';
    const harvest =
        'game_assets/runtime/audio/sfx/pruning_shear_snip_oneshot.ogg';
    final service = AudioService(
      backend: _Fake(),
      availableAssets: {plant, harvest},
    );

    expect(service.resolveCuePath(AudioCue.plantSeed), plant);
    expect(service.resolveCuePath(AudioCue.harvestSnip), harvest);
    service.dispose();
  });
  test(
    'allocates SFX voices round-robin without reusing the active slot first',
    () {
      final allocator = SfxVoiceAllocator(voiceCount: 3);
      expect(List<int>.generate(7, (_) => allocator.acquire()), [
        0,
        1,
        2,
        0,
        1,
        2,
        0,
      ]);
    },
  );

  test('rejects an empty SFX voice pool', () {
    expect(() => SfxVoiceAllocator(voiceCount: 0), throwsArgumentError);
  });
  test(
    'plays bundled cue (including _oneshot stems), skips missing/muted',
    () async {
      final fake = _Fake();
      final s = AudioService(
        backend: fake,
        availableAssets: {
          'game_assets/runtime/audio/sfx/ui_confirm_oneshot.ogg',
        },
        sfxVolume: 0.5,
      );
      expect(
        s.resolveCuePath(AudioCue.uiConfirm),
        'game_assets/runtime/audio/sfx/ui_confirm_oneshot.ogg',
      );
      await s.play(AudioCue.uiConfirm);
      await s.play(AudioCue.waterSplash);
      expect(fake.played, [
        ('game_assets/runtime/audio/sfx/ui_confirm_oneshot.ogg', 0.5),
      ]);
      s.setSfxVolume(0);
      await s.play(AudioCue.uiConfirm);
      expect(fake.played.length, 1);
      s.setSfxVolume(7);
      expect(s.sfxVolume.value, 1);
      s.dispose();
      expect(fake.disposed, isTrue);
    },
  );

  test(
    'resolves alternate stems & updates bundled catalog dynamically',
    () async {
      final fake = _Fake();
      final s = AudioService(backend: fake, availableAssets: <String>{});
      expect(s.isAvailable(AudioCue.fanSwitch), isFalse);
      s.updateAvailableAssets({
        'game_assets/runtime/audio/sfx/lever_pull_oneshot.ogg',
        'game_assets/runtime/audio/music/b_loop.ogg',
        'game_assets/runtime/audio/music/a_loop.ogg',
      });
      expect(s.isAvailable(AudioCue.fanSwitch), isTrue);
      expect(
        s.firstAvailableMusicAsset(),
        'game_assets/runtime/audio/music/a_loop.ogg',
      );
      await s.play(AudioCue.fanSwitch);
      expect(fake.played, [
        ('game_assets/runtime/audio/sfx/lever_pull_oneshot.ogg', 0.8),
      ]);
      s.dispose();
    },
  );

  test('music volume & lifecycle pause/resume work independently', () async {
    final fake = _Fake();
    final s = AudioService(
      backend: fake,
      availableAssets: {'game_assets/runtime/audio/music/a.ogg'},
    );
    await s.resumeMusic();
    expect(fake.resumed, isFalse);

    await s.startMusic('game_assets/runtime/audio/music/missing.ogg');
    expect(fake.music, isNull);

    await s.startMusic('game_assets/runtime/audio/music/a.ogg');
    expect(
      (s.currentMusicAsset, fake.music),
      ('game_assets/runtime/audio/music/a.ogg', 0.6),
    );

    await s.pauseMusic();
    await s.resumeMusic();
    expect((fake.paused, fake.resumed), (true, true));

    await s.setMusicVolume(0.2);
    expect(fake.music, 0.2);
    expect(s.sfxVolume.value, 0.8);

    await s.stopMusic();
    expect((s.currentMusicAsset, fake.stopped), (null, true));

    const silent = SilentAudioBackend();
    await silent.playSfx('x', 1);
    await silent.playMusic('x', 1);
    await silent.setMusicVolume(0.5);
    await silent.pauseMusic();
    await silent.resumeMusic();
    await silent.stopMusic();
    await silent.dispose();
    s.dispose();
  });
}
