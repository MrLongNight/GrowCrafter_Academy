import 'dart:math' as math;

/// Runtime assembly corrections kept separate from the imported calibration.
class C01RigAssembly {
  // Runtime-enforced flat render order. In particular, both segments of the
  // character's right/far arm must remain behind the torso and shoulder.
  static const _zOrder = <String, int>{
    'leg_back_shoe': 10,
    'leg_back_shin': 11,
    'leg_back_thigh': 12,
    'arm_back_upper': 15,
    'arm_back_forearm': 16,
    'arm_back_hand': 17,
    'leg_front_shoe': 29,
    'pelvis': 30,
    'leg_front_shin': 31,
    'leg_front_thigh': 32,
    'torso': 40,
    'head': 50,
    'face_eyes': 51,
    'face_mouth': 52,
    'arm_front_upper': 60,
    'arm_front_forearm': 61,
    'arm_front_hand': 62,
  };

  static const double mouthHorizontalNudge = 0.04;

  static int zIndexFor(String boneId, int calibratedZIndex) =>
      _zOrder[boneId] ?? calibratedZIndex;

  // The imported limb sheets are single-sided masters. Mirror the far-side
  // chains to create their anatomical counterparts; keep near-side artwork
  // unchanged. The root facing flip remains a separate whole-character rule.
  static const _mirroredFarSideBones = <String>{
    'arm_back_upper',
    'arm_back_forearm',
    'arm_back_hand',
    'leg_back_thigh',
    'leg_back_shin',
    'leg_back_shoe',
  };

  static bool flipXFor(String boneId) => _mirroredFarSideBones.contains(boneId);
}

/// Small immutable vector used by the C01 rig solver (pixels in rig space).
class C01Vector2 {
  const C01Vector2(this.x, this.y);
  final double x;
  final double y;
  static const zero = C01Vector2(0, 0);
  static const one = C01Vector2(1, 1);
}

class C01Size2 {
  const C01Size2(this.width, this.height);
  final double width;
  final double height;
}

/// Immutable bone input. Parent links are used only for FK; render order is
/// independent and is returned as a flat z-sorted list.
class C01RigBone {
  const C01RigBone({
    required this.id,
    required this.spriteId,
    required this.zIndex,
    required this.pivot,
    required this.attachOnParent,
    this.parentId,
    this.tint,
    this.flipXInLocal = false,
    this.localAngleRad = 0,
    this.baseRotationRad = 0,
    this.attachmentPivot,
    this.localOffset = C01Vector2.zero,
    this.localScale = C01Vector2.one,
  });
  final String id;
  final String spriteId;
  final String? parentId;
  final int zIndex;
  final C01Vector2 pivot;
  final C01Vector2 attachOnParent;
  final String? tint;
  final bool flipXInLocal;
  final double localAngleRad;
  final double baseRotationRad;

  /// Optional sprite-specific wrist pivot used for child attachment only.
  final C01Vector2? attachmentPivot;
  final C01Vector2 localOffset;
  final C01Vector2 localScale;
}

class C01BoneTransform {
  const C01BoneTransform({
    required this.bone,
    required this.worldPosition,
    required this.worldAngleRad,
    required this.worldScale,
  });
  final C01RigBone bone;
  final C01Vector2 worldPosition;
  final double worldAngleRad;
  final C01Vector2 worldScale;
}

/// Solves parent transforms in topological order, then exposes a separate
/// stable z-order for rendering. Y increases downward, matching Flutter/Flame.
class C01RigSolver {
  const C01RigSolver();

  List<C01BoneTransform> solve({
    required List<C01RigBone> bonesInParentOrder,
    required Map<String, C01Size2> targetSizes,
    List<String> groundFootIds = const ['leg_front_shoe', 'leg_back_shoe'],
  }) {
    final byId = <String, C01RigBone>{};
    for (final bone in bonesInParentOrder) {
      if (byId.containsKey(bone.id)) {
        throw ArgumentError('Duplicate C01 bone id: ' + bone.id);
      }
      if (!targetSizes.containsKey(bone.spriteId)) {
        throw ArgumentError('Missing target size for ' + bone.spriteId);
      }
      if (bone.parentId != null && !byId.containsKey(bone.parentId)) {
        throw ArgumentError(
          'Bone ${bone.id} must follow parent ${bone.parentId}.',
        );
      }
      byId[bone.id] = bone;
    }

    final solved = <String, C01BoneTransform>{};
    for (final bone in bonesInParentOrder) {
      final angle = bone.localAngleRad + bone.baseRotationRad;
      final parentId = bone.parentId;
      if (parentId == null) {
        solved[bone.id] = C01BoneTransform(
          bone: bone,
          worldPosition: bone.localOffset,
          worldAngleRad: angle,
          worldScale: bone.localScale,
        );
        continue;
      }

      final parent = solved[parentId]!;
      final parentSize = targetSizes[parent.bone.spriteId]!;
      final dx =
          (bone.attachOnParent.x -
              (parent.bone.attachmentPivot ?? parent.bone.pivot).x) *
          parentSize.width *
          parent.worldScale.x;
      final dy =
          (bone.attachOnParent.y -
              (parent.bone.attachmentPivot ?? parent.bone.pivot).y) *
          parentSize.height *
          parent.worldScale.y;
      final c = math.cos(parent.worldAngleRad);
      final s = math.sin(parent.worldAngleRad);
      final rx = dx * c - dy * s;
      final ry = dx * s + dy * c;
      solved[bone.id] = C01BoneTransform(
        bone: bone,
        worldPosition: C01Vector2(
          parent.worldPosition.x + rx + bone.localOffset.x,
          parent.worldPosition.y + ry + bone.localOffset.y,
        ),
        worldAngleRad: parent.worldAngleRad + angle,
        worldScale: C01Vector2(
          parent.worldScale.x * bone.localScale.x,
          parent.worldScale.y * bone.localScale.y,
        ),
      );
    }

    var maxFootY = double.negativeInfinity;
    for (final footId in groundFootIds) {
      final shoe = solved[footId];
      if (shoe == null) continue;
      final size = targetSizes[shoe.bone.spriteId]!;
      final bottom = (1 - shoe.bone.pivot.y) * size.height * shoe.worldScale.y;
      final xFront =
          (0.85 - shoe.bone.pivot.x) * size.width * shoe.worldScale.x;
      final xBack = (0.15 - shoe.bone.pivot.x) * size.width * shoe.worldScale.x;
      final c = math.cos(shoe.worldAngleRad);
      final s = math.sin(shoe.worldAngleRad);
      final y1 = shoe.worldPosition.y + xFront * s + bottom * c;
      final y2 = shoe.worldPosition.y + xBack * s + bottom * c;
      maxFootY = math.max(maxFootY, math.max(y1, y2));
    }

    final groundOffset = maxFootY.isFinite ? maxFootY : 0.0;
    final result = solved.values.map((transform) {
      return C01BoneTransform(
        bone: transform.bone,
        worldPosition: C01Vector2(
          transform.worldPosition.x,
          transform.worldPosition.y - groundOffset,
        ),
        worldAngleRad: transform.worldAngleRad,
        worldScale: transform.worldScale,
      );
    }).toList();
    result.sort((a, b) {
      final z = a.bone.zIndex.compareTo(b.bone.zIndex);
      return z != 0
          ? z
          : bonesInParentOrder
                .indexOf(a.bone)
                .compareTo(bonesInParentOrder.indexOf(b.bone));
    });
    return result;
  }
}
