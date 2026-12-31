import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';

void main() {
  group('SceneAudioRouter', () {
    test('routes matrix-backed actions to exact cue IDs', () {
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s01Growshop.folderName,
          SceneAudioAction.purchase,
        ),
        's01.shop.transaction',
      );
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s02Seedshop.folderName,
          SceneAudioAction.purchase,
        ),
        's02.purchase',
      );
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s04SchlafzimmerGrowzelt.folderName,
          SceneAudioAction.plant,
        ),
        's04.seed.plant',
      );
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s04SchlafzimmerGrowzelt.folderName,
          SceneAudioAction.water,
        ),
        's04.water',
      );
    });

    test('does not substitute cues for unsupported scene/action pairs', () {
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s03Wohnzimmer.folderName,
          SceneAudioAction.plant,
        ),
        isNull,
      );
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s04SchlafzimmerGrowzelt.folderName,
          SceneAudioAction.purchase,
        ),
        isNull,
      );
      expect(
        SceneAudioRouter.cueFor(
          SceneId.s01Growshop.folderName,
          SceneAudioAction.examPass,
        ),
        isNull,
      );
    });

    test('every configured route references a P0 matrix cue', () {
      const p0CueIds = {
        's01.shop.transaction',
        's02.purchase',
        's04.seed.plant',
        's04.water',
        'global.ui.button',
        'global.ui.error',
        's04.curing.workflow',
      };
      for (final sceneRoutes in SceneAudioRouter.routes.values) {
        for (final cueId in sceneRoutes.values) {
          expect(p0CueIds, contains(cueId));
        }
      }
    });

    test('exam pass remains unmapped until a P0 exam cue exists', () {
      for (final scene in SceneId.values) {
        expect(
          SceneAudioRouter.cueFor(
            scene.folderName,
            SceneAudioAction.examPass,
          ),
          isNull,
        );
      }
    });
  });
}
