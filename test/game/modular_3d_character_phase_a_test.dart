// dart format off
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/glb_character_model.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();


  group('Western comic character rendering geometry', () {
    test('contact shadow follows character width and stays bounded', () {
      expect(characterGroundShadowWidth(20), 48);
      expect(characterGroundShadowWidth(80), closeTo(57.6, 0.0001));
      expect(characterGroundShadowWidth(200), 72);
    });

    test('outer contour remains legible across render scales', () {
      expect(characterOutlineHalfWidth(0.5), 0.62);
      expect(characterOutlineHalfWidth(1), closeTo(0.86, 0.0001));
      expect(characterOutlineHalfWidth(2), 1.04);
    });

    test('lowest projected vertex is anchored to the ground baseline', () {
      for (final fitScale in [24.0, 64.0, 120.0]) {
        final offset = characterGroundOffsetY(
          maxY: 2.4,
          fitScale: fitScale,
        );
        expect(offset + 2.4 * fitScale, closeTo(207, 0.0001));
      }
    });
  });

  group('Bundled modular character GLB', () {
    test('loads the starter mesh and its named action clips', () async {
      final model = await GlbCharacterModel.load();
      expect(model.primitives, isNotEmpty);
      expect(model.hasSkin, isTrue);
      expect(
        model.primitives.any((primitive) => primitive.jointIndices.isNotEmpty),
        isTrue,
      );
      expect(
        model.primitives.any((primitive) => primitive.jointWeights.isNotEmpty),
        isTrue,
      );
      final skinnedBody = model.primitives.firstWhere(
        (primitive) =>
            (primitive.name == 'body_male' ||
                primitive.name.startsWith('body_male-')) &&
            primitive.skinIndex != null,
      );
      final restPose = model.posePositions(skinnedBody, 'idle', 0);
      final walkingPose = model.posePositions(skinnedBody, 'walk', 0.25);
      expect(
        List<int>.generate(restPose.length, (index) => index).any((index) {
          final rest = restPose[index];
          final walking = walkingPose[index];
          return (rest.x - walking.x).abs() > 0.00001 ||
              (rest.y - walking.y).abs() > 0.00001 ||
              (rest.z - walking.z).abs() > 0.00001;
        }),
        isTrue,
      );
      expect(
        model.animationNames,
        containsAll([
          'idle',
          'walk',
          'run',
          'inspect',
          'wave',
          'water_plant',
          'harvest',
          'celebrate',
          'idle_talking',
          'idle_torch',
          'walk_formal',
          'jog',
          'crouch_idle',
          'crouch_walk',
          'sit_enter',
          'sit_idle',
          'sit_talking',
          'sit_exit',
          'interact',
          'pickup_table',
          'fixing_kneeling',
          'push',
          'dance',
          'jump_start',
          'jump_loop',
          'jump_land',
          'roll',
          'driving',
          'swim_idle',
          'swim_fwd',
        ]),
      );
      for (final action in [
        'turn',
        'face_target',
        'interact_reach',
        'use_tool',
        'water',
        'plant_seed',
        'harvest',
        'celebrate',
        'wave',
        'waiting',
        'walk_formal',
        'run',
        'crouch',
        'crouch_walk',
        'sit',
        'sit_talking',
        'sit_exit',
        'pickup',
        'fixing',
        'carry',
        'jump',
        'roll',
        'drive',
        'swim',
        'swim_fwd',
      ]) {
        final resolved = resolveCharacterAnimationClip(
          action,
          model.animationNames,
        );
        expect(
          model.animationNames.contains(resolved),
          isTrue,
          reason: 'Action "$action" must resolve to an authored GLB clip.',
        );
      }
      expect(
        resolveCharacterAnimationClip(
          'jump',
          model.animationNames,
          phase: 0.1,
        ),
        'jump_start',
      );
      expect(
        resolveCharacterAnimationClip(
          'jump',
          model.animationNames,
          phase: 0.5,
        ),
        'jump_loop',
      );
      expect(
        resolveCharacterAnimationClip(
          'jump',
          model.animationNames,
          phase: 0.9,
        ),
        'jump_land',
      );
      expect(resolveCharacterAnimationClip('water', {'idle'}), 'idle');
      expect(resolveCharacterAnimationClip('unknown', {}), 'unknown');
      for (final action in model.animationNames) {
        final pose = model.posePositions(skinnedBody, action, 0.37);
        expect(pose, hasLength(skinnedBody.positions.length));
        expect(
          pose.every(
            (point) =>
                point.x.isFinite && point.y.isFinite && point.z.isFinite,
          ),
          isTrue,
          reason: 'Animation "$action" must produce finite skinned vertices.',
        );
      }
    });

    test('rejects malformed GLB data so the painter can use its fallback', () {
      expect(
        () => GlbCharacterModel.parse(Uint8List(12)),
        throwsA(isA<FormatException>()),
      );
    });
  });
  group('Character control and animation contract', () {
    test('supports all configured movement modes', () {
      expect(PlayerControlMode.values, hasLength(3));
      expect(PlayerControlMode.hybridTap, isNotNull);
      expect(PlayerControlMode.clickToActionOnly, isNotNull);
      expect(PlayerControlMode.floatingJoystick, isNotNull);
    });

    test('maps scene movement vectors to canonical yaw', () {
      expect(yawDegreesForWalkVector(const Offset(1, 0)), 90);
      expect(yawDegreesForWalkVector(const Offset(-1, 0)), -90);
      expect(yawDegreesForWalkVector(const Offset(0, 1)), 0);
      expect(yawDegreesForWalkVector(const Offset(0, -1)), 180);
    });

    test('selects idle, walk and hotspot inspect actions', () {
      expect(characterAnimationActionFor(walking: false, idleAction: 'idle'), 'idle');
      expect(characterAnimationActionFor(walking: true, idleAction: 'idle'), 'walk');
      expect(characterAnimationActionFor(walking: false, idleAction: 'inspect'), 'inspect');
    });
  });

  group('Walker movement modes', () {
    test('interpolates headings along the shortest angular path', () {
      expect(
        interpolateYawDegrees(
          startDegrees: 350,
          endDegrees: 10,
          progress: 0.5,
        ),
        closeTo(360, 0.0001),
      );
      expect(
        interpolateYawDegrees(
          startDegrees: 179,
          endDegrees: -179,
          progress: 0.5,
        ),
        closeTo(180, 0.0001),
      );
      expect(
        interpolateYawDegrees(
          startDegrees: 10,
          endDegrees: 20,
          progress: 2,
        ),
        closeTo(20, 0.0001),
      );
    });

    testWidgets('shows the destination marker only while walking', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                child: ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(const Offset(300, 310));
      await tester.pump();
      expect(
        find.byKey(const Key('walker-target-indicator')),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.byKey(const Key('walker-target-indicator')),
        findsNothing,
      );
    });

    testWidgets('clickToActionOnly ignores free-floor taps', (tester) async {
      var footsteps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                controlMode: PlayerControlMode.clickToActionOnly,
                onFootstep: () => footsteps++,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );
      await tester.tapAt(const Offset(300, 310));
      await tester.pump(const Duration(seconds: 1));
      expect(footsteps, 0);
    });

    testWidgets('hybridTap walks when the free floor is tapped', (tester) async {
      var footsteps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                controlMode: PlayerControlMode.hybridTap,
                onFootstep: () => footsteps++,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );
      await tester.tapAt(const Offset(300, 310));
      await tester.pump(const Duration(milliseconds: 900));
      expect(footsteps, greaterThan(0));
    });

    testWidgets('floatingJoystick displays its branded control while dragging', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                controlMode: PlayerControlMode.floatingJoystick,
                child: ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(const Offset(300, 300));
      await gesture.moveBy(const Offset(24, 0));
      await tester.pump();
      expect(find.byKey(const Key('walker-floating-joystick')), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(find.byKey(const Key('walker-floating-joystick')), findsNothing);
    });
  });

  group('Character appearance serialization', () {
    test('round trips selected wardrobe slots and palette', () {
      const profile = CharacterAppearanceProfile(
        bodyType: CharacterBodyType.female,
        selectedItemIds: {WardrobeSlot.hair: 'hair_short_01'},
        skinTone: 0xFFCC9977,
        chestBadgeId: 'academy_badge',
      );
      final restored = CharacterAppearanceProfile.fromJson(profile.toJson());
      expect(restored.bodyType, CharacterBodyType.female);
      expect(restored.selectedItemIds[WardrobeSlot.hair], 'hair_short_01');
      expect(restored.skinTone, 0xFFCC9977);
      expect(restored.chestBadgeId, 'academy_badge');
    });
  });

  group('Wardrobe entitlements', () {
    test('course rewards accept both persisted completion-key formats', () {
      final unlockMap = <String, Object?>{
        'courseId': 'indoor_basics',
        'parts': {
          'part_1': 'genetics',
          'part_2': 'substrate_pots',
        },
      };
      final legacy = WardrobeEntitlement.fromProgressData(
        courseUnlockMap: unlockMap,
        courseProgress: {
          'completedPartKeys': [
            'indoor_basics::part_1',
            'indoor_basics::part_2',
          ],
        },
        completedUnitIds: const {},
        completedStageIds: const {},
      );
      final current = WardrobeEntitlement.fromProgressData(
        courseUnlockMap: unlockMap,
        courseProgress: {
          'completedPartKeys': [
            'indoor_basics/part_1',
            'indoor_basics/part_2',
          ],
        },
        completedUnitIds: const {},
        completedStageIds: const {},
      );
      const reward = UnlockRequirement(
        type: UnlockType.courseReward,
        requiredCourseOrSkillId: 'indoor_basics',
      );
      expect(legacy.isUnlocked(reward), isTrue);
      expect(current.isUnlocked(reward), isTrue);
    });

    test('partial section progress cannot grant a completed-course reward', () {
      final entitlement = WardrobeEntitlement.fromProgressData(
        courseUnlockMap: {
          'courseId': 'indoor_basics',
          'parts': {'part_1': 'genetics', 'part_2': 'substrate_pots'},
        },
        courseProgress: {
          'part_1': {
            'courseId': 'indoor_basics',
            'partId': 'part_1',
            'understoodSectionIds': ['section_1'],
          },
        },
        completedUnitIds: const {},
        completedStageIds: const {},
      );
      expect(
        entitlement.isUnlocked(const UnlockRequirement(
          type: UnlockType.courseReward,
          requiredCourseOrSkillId: 'indoor_basics',
        )),
        isFalse,
      );
    });

    test('free, course and skill milestones use actual progress ids', () {
      final entitlement = WardrobeEntitlement(
        completedUnitIds: {'T1_E01'},
        completedStageIds: {'T1_S1'},
        completedCourseIds: {'indoor_basics'},
        validSkillIds: {'T1_E01', 'T1_S1'},
      );
      expect(entitlement.isUnlocked(
        const UnlockRequirement(type: UnlockType.freeBasic),
      ), isTrue);
      expect(entitlement.isUnlocked(const UnlockRequirement(
        type: UnlockType.courseReward,
        requiredCourseOrSkillId: 'indoor_basics',
      )), isTrue);
      expect(entitlement.isUnlocked(const UnlockRequirement(
        type: UnlockType.skillMilestone,
        requiredCourseOrSkillId: 'T1_E01',
      )), isTrue);
    });

    test('IAP remains locked until explicitly enabled for preview', () {
      final entitlement = WardrobeEntitlement(
        completedUnitIds: const {},
        completedStageIds: const {},
        completedCourseIds: const {},
      );
      const pack = UnlockRequirement(
        type: UnlockType.iapPack,
        iapPackId: 'founder_pack',
        displayPriceLabel: 'Preview',
      );
      expect(entitlement.isUnlocked(pack), isFalse);
      entitlement.unlockPackForDevPreview('founder_pack');
      expect(entitlement.isUnlocked(pack), isTrue);
    });
  });
}
// dart format on
