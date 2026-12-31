import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';

void main() {
  group('SceneAudioRouter', () {
    test('routes matrix-backed actions to exact cue IDs', () {
      expect(
        SceneAudioRouter.cueFor('S01_growshop', SceneAudioAction.purchase),
        's01.shop.transaction',
      );
      expect(
        SceneAudioRouter.cueFor('S02_seedshop', SceneAudioAction.purchase),
        's02.purchase',
      );
      expect(
        SceneAudioRouter.cueFor(
          'S04_schlafzimmer_growzelt',
          SceneAudioAction.plant,
        ),
        's04.seed.plant',
      );
      expect(
        SceneAudioRouter.cueFor(
          'S04_schlafzimmer_growzelt',
          SceneAudioAction.water,
        ),
        's04.water',
      );
    });

    test('does not substitute cues for unsupported scene/action pairs', () {
      expect(
        SceneAudioRouter.cueFor('S03_wohnzimmer', SceneAudioAction.plant),
        isNull,
      );
      expect(
        SceneAudioRouter.cueFor(
          'S04_schlafzimmer_growzelt',
          SceneAudioAction.purchase,
        ),
        isNull,
      );
      expect(
        SceneAudioRouter.cueFor('S01_growshop', SceneAudioAction.examPass),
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
      const sceneIds = [
        'S01_growshop',
        'S02_seedshop',
        'S03_wohnzimmer',
        'S04_schlafzimmer_growzelt',
        'S05_stadtstrasse_01',
        'S06_stadtstrasse_02',
        'S07_balkon',
        'S08_stadtpark',
        'S09_job_lager',
        'S10_entsorgung',
      ];
      for (final sceneId in sceneIds) {
        expect(
          SceneAudioRouter.cueFor(sceneId, SceneAudioAction.examPass),
          isNull,
        );
      }
    });
  });
}
