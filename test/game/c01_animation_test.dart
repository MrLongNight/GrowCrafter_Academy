import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/c01_animation.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('C01AnimationClip', () {
    test('samples keyframes and clamps progress to clip boundaries', () {
      final clip = C01AnimationClip(
        id: 'reach',
        duration: const Duration(milliseconds: 500),
        keyframes: const [
          C01Keyframe(0, C01Pose.neutral, easing: c01Linear),
          C01Keyframe(1, C01Pose(rightArm: 1), easing: c01Linear),
        ],
      );

      expect(clip.sample(0).rightArm, 0);
      expect(clip.sample(0.5).rightArm, 0.5);
      expect(clip.sample(2).rightArm, 1);
    });

    test('rejects unordered keyframes', () {
      expect(
        () => C01AnimationClip(
          id: 'invalid',
          duration: const Duration(milliseconds: 100),
          keyframes: const [
            C01Keyframe(0, C01Pose.neutral),
            C01Keyframe(0.8, C01Pose(rightArm: 1)),
            C01Keyframe(0.7, C01Pose.neutral),
            C01Keyframe(1, C01Pose.neutral),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('C01AnimationPlayer', () {
    test('plays a one-shot and returns to idle when it completes', () {
      final player = C01AnimationPlayer();

      expect(player.playAction('interact_reach'), isTrue);
      expect(player.activeActionId, 'interact_reach');
      final activePose = player.advance(const Duration(milliseconds: 300));
      expect(activePose.handReach, greaterThan(0));
      player.advance(const Duration(seconds: 1));
      expect(player.isActionPlaying, isFalse);
      expect(player.advance(Duration.zero), C01Pose.neutral);
    });

    test('jump preview lifts the body and returns to neutral', () {
      final player = C01AnimationPlayer();

      expect(player.playAction('jump'), isTrue);
      final airborne = player.advance(const Duration(milliseconds: 450));
      expect(airborne.bodyBob, greaterThan(0.1));
      expect(airborne.leftArm, isNot(0));
      player.advance(const Duration(seconds: 1));
      expect(player.isActionPlaying, isFalse);
    });

    test('blends into an action and back to the persistent locomotion', () {
      final clip = C01AnimationClip(
        id: 'blend_test',
        duration: const Duration(milliseconds: 200),
        blendOut: const Duration(milliseconds: 100),
        keyframes: const [
          C01Keyframe(0, C01Pose.neutral, easing: c01Linear),
          C01Keyframe(1, C01Pose(rightArm: 1), easing: c01Linear),
        ],
      );
      final player = C01AnimationPlayer(
        locomotion: C01Locomotion.walk,
        clips: {'blend_test': clip},
      );
      player.advance(const Duration(milliseconds: 100));
      expect(player.playAction('blend_test'), isTrue);
      final entering = player.advance(const Duration(milliseconds: 50));
      expect(entering.rightArm.abs(), lessThan(0.25));
      player.advance(const Duration(milliseconds: 200));
      final leaving = player.advance(const Duration(milliseconds: 50));
      expect(leaving.leftLeg, isNot(0));
      player.advance(const Duration(milliseconds: 100));
      expect(player.isActionPlaying, isFalse);
    });

    test('reduced motion clears a previously active action context', () {
      final player = C01AnimationPlayer();
      player.playAction(
        'water',
        context: const C01ActionContext(objectId: 'pot'),
      );
      player.reducedMotion = true;
      expect(player.advance(Duration.zero), C01Pose.neutral);
      expect(player.activeContext, isNull);
      expect(player.isActionPlaying, isFalse);
    });

    test('looping clips remain active and wrap their normalized time', () {
      final loop = C01AnimationClip(
        id: 'loop_test',
        duration: const Duration(milliseconds: 400),
        mode: C01ClipMode.loop,
        keyframes: const [
          C01Keyframe(0, C01Pose.neutral, easing: c01Linear),
          C01Keyframe(1, C01Pose(rightArm: 1), easing: c01Linear),
        ],
      );
      final player = C01AnimationPlayer(clips: {'loop_test': loop});
      expect(player.playClip('loop_test'), isTrue);
      expect(player.advance(const Duration(milliseconds: 200)).rightArm, 0.5);
      expect(player.advance(const Duration(milliseconds: 400)).rightArm, 0.5);
      expect(player.isActionPlaying, isTrue);
      expect(player.playAction('loop_test'), isFalse);
    });

    test('action context remains available until completion or cancel', () {
      final player = C01AnimationPlayer();
      const context = C01ActionContext(
        targetX: 0.72,
        targetY: 0.41,
        sceneId: 'S04_schlafzimmer_growzelt',
        targetId: 'grow_pot_hotspot',
        objectId: 'grow_pot_01',
      );

      expect(player.playAction('water', context: context), isTrue);
      expect(player.activeContext?.sceneId, 'S04_schlafzimmer_growzelt');
      expect(player.activeContext?.targetId, 'grow_pot_hotspot');
      expect(player.activeContext?.objectId, 'grow_pot_01');
      player.cancelAction();
      expect(player.activeContext, isNull);
    });

    test('higher priority action replaces a lower priority action', () {
      final player = C01AnimationPlayer();

      expect(player.playAction('inspect'), isTrue);
      expect(player.playAction('celebrate'), isTrue);
      expect(player.activeActionId, 'celebrate');
    });

    test('lower priority action cannot interrupt a current action', () {
      final player = C01AnimationPlayer();

      expect(player.playAction('celebrate'), isTrue);
      expect(player.playAction('react'), isFalse);
      expect(player.activeActionId, 'celebrate');
    });

    test('locomotion resumes after one-shot completion', () {
      final player = C01AnimationPlayer(locomotion: C01Locomotion.walk);

      player.playAction('water');
      player.advance(const Duration(seconds: 2));
      final walkingPose = player.advance(const Duration(milliseconds: 100));
      expect(walkingPose.leftLeg, isNot(0));
    });

    test('reduced motion suppresses actions and all animated poses', () {
      final player = C01AnimationPlayer(reducedMotion: true);

      expect(player.playAction('water'), isFalse);
      expect(player.advance(const Duration(seconds: 1)), C01Pose.neutral);
      expect(player.isActionPlaying, isFalse);
    });

    test('cancelling an action preserves the locomotion state', () {
      final player = C01AnimationPlayer(locomotion: C01Locomotion.walk);

      expect(player.playAction('water'), isTrue);
      player.cancelAction();
      expect(player.isActionPlaying, isFalse);
      expect(
        player.advance(const Duration(milliseconds: 100)).leftLeg,
        isNot(0),
      );
    });

    test(
      'immediate cancellation clears transitions without changing locomotion',
      () {
        final player = C01AnimationPlayer(locomotion: C01Locomotion.walk);
        expect(player.playAction('water'), isTrue);
        player.cancelAction(immediate: true);
        expect(player.isActionPlaying, isFalse);
        final resumed = player.advance(Duration.zero);
        expect(resumed.leftArm, 0);
        expect(resumed.leftLeg, 0);
      },
    );

    test('unknown actions are safely rejected', () {
      expect(C01AnimationPlayer().playAction('not-a-clip'), isFalse);
    });
  });

  testWidgets('modular C01 renderer exposes the shared action API', (
    tester,
  ) async {
    final characterKey = GlobalKey<C01CharacterSpriteState>();
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 240,
          height: 500,
          child: C01CharacterSprite(key: characterKey),
        ),
      ),
    );

    expect(
      characterKey.currentState!.playAction(
        'water',
        context: const C01ActionContext(
          targetX: 0.6,
          targetY: 0.4,
          sceneId: 'S04_schlafzimmer_growzelt',
          targetId: 'grow_pot_hotspot',
          objectId: 'grow_pot_01',
        ),
      ),
      isTrue,
    );
    expect(
      characterKey.currentState!.activeActionContext?.sceneId,
      'S04_schlafzimmer_growzelt',
    );
    expect(
      characterKey.currentState!.activeActionContext?.targetId,
      'grow_pot_hotspot',
    );
    expect(
      characterKey.currentState!.activeActionContext?.objectId,
      'grow_pot_01',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    const rigKey = Key('c01-character-modular-rig');
    for (var attempt = 0; attempt < 20; attempt++) {
      if (find.byKey(rigKey).evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    expect(find.byKey(rigKey), findsOneWidget);
    expect(characterKey.currentState!.isActionPlaying, isFalse);
    expect(characterKey.currentState!.activeActionContext, isNull);
    expect(characterKey.currentState!.playAction('unknown_action'), isFalse);
  });

  test('MVP action library includes core gameplay interactions', () {
    expect(
      C01AnimationLibrary.clips.keys,
      containsAll([
        'turn',
        'face_target',
        'interact_reach',
        'inspect',
        'use_tool',
        'water',
        'plant_seed',
        'harvest',
        'carry',
        'place',
        'celebrate',
        'jump',
        'react',
      ]),
    );
  });
}
