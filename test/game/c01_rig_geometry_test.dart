import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/c01_rig_geometry.dart';

void main() {
  group('C01RigAssembly', () {
    test(
      'mirrors far-side arm and leg chains, including hands and shoes',
      () {
        for (final id in [
          'arm_back_upper',
          'arm_back_forearm',
          'arm_back_hand',
          'leg_back_thigh',
          'leg_back_shin',
          'leg_back_shoe',
        ]) {
          expect(C01RigAssembly.flipXFor(id), isTrue, reason: id);
        }
        for (final id in [
          'arm_front_upper',
          'arm_front_forearm',
          'arm_front_hand',
          'leg_front_thigh',
          'leg_front_shin',
          'leg_front_shoe',
          'torso',
          'head',
        ]) {
          expect(C01RigAssembly.flipXFor(id), isFalse, reason: id);
        }
      },
    );
  });

  group('C01RigSolver', () {
    test('solves child attachment in parent world rotation', () {
      const root = C01RigBone(
        id: 'root',
        spriteId: 'root',
        zIndex: 30,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0.5),
        localOffset: C01Vector2(10, 20),
        localAngleRad: math.pi / 2,
      );
      const child = C01RigBone(
        id: 'child',
        parentId: 'root',
        spriteId: 'child',
        zIndex: 10,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0),
      );
      final result = const C01RigSolver().solve(
        bonesInParentOrder: const [root, child],
        targetSizes: const {
          'root': C01Size2(100, 100),
          'child': C01Size2(20, 20),
        },
        groundFootIds: const [],
      );
      final transform = result.firstWhere((x) => x.bone.id == 'child');
      expect(transform.worldPosition.x, closeTo(60, 0.0001));
      expect(transform.worldPosition.y, closeTo(20, 0.0001));
      expect(transform.worldAngleRad, closeTo(math.pi / 2, 0.0001));
    });

    test('uses calibrated sprite wrist pivot for child attachment', () {
      const root = C01RigBone(
        id: 'hand',
        spriteId: 'hand',
        zIndex: 10,
        pivot: C01Vector2(0.5, 0.5),
        attachmentPivot: C01Vector2(0.25, 0.25),
        attachOnParent: C01Vector2(0.5, 0.5),
      );
      const child = C01RigBone(
        id: 'held_item',
        parentId: 'hand',
        spriteId: 'item',
        zIndex: 11,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.25, 0.25),
      );
      final result = const C01RigSolver().solve(
        bonesInParentOrder: const [root, child],
        targetSizes: const {
          'hand': C01Size2(100, 100),
          'item': C01Size2(20, 20),
        },
        groundFootIds: const [],
      );
      final heldItem = result.firstWhere((x) => x.bone.id == 'held_item');
      expect(heldItem.worldPosition.x, closeTo(0, 0.0001));
      expect(heldItem.worldPosition.y, closeTo(0, 0.0001));
    });

    test('returns a flat z-sorted render list', () {
      const root = C01RigBone(
        id: 'root',
        spriteId: 'root',
        zIndex: 40,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0.5),
      );
      const child = C01RigBone(
        id: 'child',
        parentId: 'root',
        spriteId: 'child',
        zIndex: 12,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0.5),
      );
      final result = const C01RigSolver().solve(
        bonesInParentOrder: const [root, child],
        targetSizes: const {
          'root': C01Size2(10, 10),
          'child': C01Size2(10, 10),
        },
        groundFootIds: const [],
      );
      expect(result.map((x) => x.bone.id), ['child', 'root']);
    });

    test('ground clamps both shoes to y=0', () {
      const pelvis = C01RigBone(
        id: 'pelvis',
        spriteId: 'pelvis',
        zIndex: 30,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0.5),
        localOffset: C01Vector2(0, -206),
      );
      const frontThigh = C01RigBone(
        id: 'leg_front_thigh',
        parentId: 'pelvis',
        spriteId: 'thigh',
        zIndex: 22,
        pivot: C01Vector2(0.5, 0.14),
        attachOnParent: C01Vector2(0.38, 0.5),
      );
      const backThigh = C01RigBone(
        id: 'leg_back_thigh',
        parentId: 'pelvis',
        spriteId: 'thigh',
        zIndex: 12,
        pivot: C01Vector2(0.5, 0.14),
        attachOnParent: C01Vector2(0.60, 0.5),
      );
      const frontShin = C01RigBone(
        id: 'front_shin',
        parentId: 'leg_front_thigh',
        spriteId: 'shin',
        zIndex: 21,
        pivot: C01Vector2(0.5, 0.12),
        attachOnParent: C01Vector2(0.5, 0.86),
      );
      const backShin = C01RigBone(
        id: 'back_shin',
        parentId: 'leg_back_thigh',
        spriteId: 'shin',
        zIndex: 11,
        pivot: C01Vector2(0.5, 0.12),
        attachOnParent: C01Vector2(0.5, 0.86),
      );
      const frontShoe = C01RigBone(
        id: 'leg_front_shoe',
        parentId: 'front_shin',
        spriteId: 'shoe',
        zIndex: 20,
        pivot: C01Vector2(0.28, 0.28),
        attachOnParent: C01Vector2(0.5, 0.88),
      );
      const backShoe = C01RigBone(
        id: 'leg_back_shoe',
        parentId: 'back_shin',
        spriteId: 'shoe',
        zIndex: 10,
        pivot: C01Vector2(0.28, 0.28),
        attachOnParent: C01Vector2(0.5, 0.88),
      );
      final result = const C01RigSolver().solve(
        bonesInParentOrder: const [
          pelvis,
          frontThigh,
          backThigh,
          frontShin,
          backShin,
          frontShoe,
          backShoe,
        ],
        targetSizes: const {
          'pelvis': C01Size2(87, 108),
          'thigh': C01Size2(55, 116),
          'shin': C01Size2(46, 116),
          'shoe': C01Size2(66, 48),
        },
      );
      final byId = {for (final transform in result) transform.bone.id: transform};
      double bottom(String id) =>
          byId[id]!.worldPosition.y + (1 - byId[id]!.bone.pivot.y) * 48;
      expect(bottom('leg_front_shoe'), closeTo(0, 0.0001));
      expect(bottom('leg_back_shoe'), lessThanOrEqualTo(0.0001));
    });

    test('rejects a child listed before its parent', () {
      const child = C01RigBone(
        id: 'child',
        parentId: 'root',
        spriteId: 'child',
        zIndex: 1,
        pivot: C01Vector2(0.5, 0.5),
        attachOnParent: C01Vector2(0.5, 0.5),
      );
      expect(
        () => const C01RigSolver().solve(
          bonesInParentOrder: const [child],
          targetSizes: const {'child': C01Size2(10, 10)},
          groundFootIds: const [],
        ),
        throwsArgumentError,
      );
    });
  });
}
