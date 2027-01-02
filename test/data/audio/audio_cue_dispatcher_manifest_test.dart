import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/audio/audio_cue_dispatcher.dart';
import 'package:growcrafter_academy/core/audio/audio_service.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';
import 'package:growcrafter_academy/data/audio/ogg_audio_service.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';

final class _RecordingAudioBackend implements AudioBackend {
  final played = <String>[];

  @override
  Future<bool> play(
    String assetPath, {
    required AudioChannel channel,
    required bool loop,
  }) async {
    played.add(assetPath);
    return true;
  }

  @override
  Future<void> stop(AudioChannel channel) async {}

  @override
  Future<void> setVolume(AudioChannel channel, double volume) async {}

  @override
  Future<bool> requestFocus() async => true;

  @override
  Future<void> releaseFocus() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}
}

void main() {
  test(
    'fromManifest dispatches approved cues through OggAudioService',
    () async {
      final backend = _RecordingAudioBackend();
      final service = OggAudioService(backend);
      final dispatcher = AudioCueDispatcher.fromManifest(
        audioService: service,
        manifest: {
          'cues': [
            {'id': 's04.seed.plant', 'status': 'approved'},
          ],
        },
      );

      final played = await dispatcher.dispatch(
        sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
        action: SceneAudioAction.plant,
      );

      expect(played, isTrue);
      expect(backend.played, [
        'game_assets/runtime/audio/sfx/s04_seed_plant.ogg',
      ]);
    },
  );

  test('fromManifest keeps pending approval cues silent', () async {
    final backend = _RecordingAudioBackend();
    final service = OggAudioService(backend);
    final dispatcher = AudioCueDispatcher.fromManifest(
      audioService: service,
      manifest: {
        'cues': [
          {'id': 's04.water', 'status': 'pending_approval'},
        ],
      },
    );

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.water,
    );

    expect(played, isFalse);
    expect(backend.played, isEmpty);
  });

  test('forAudioService uses the manifest-derived allowlist', () async {
    final backend = _RecordingAudioBackend();
    final service = OggAudioService(backend);
    final dispatcher = AudioCueDispatcher.forAudioService(
      audioService: service,
      approvedCueIds: {'s04.water'},
    );

    final played = await dispatcher.dispatch(
      sceneFolderName: SceneId.s04SchlafzimmerGrowzelt.folderName,
      action: SceneAudioAction.water,
    );

    expect(played, isTrue);
    expect(backend.played, ['game_assets/runtime/audio/sfx/s04_water.ogg']);
  });
}
