import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/glb_character_model.dart';
import 'package:material_ui/material_ui.dart';

/// Maps wardrobe IDs of older savegames and the onboarding quick controls to
/// catalog IDs that match the mesh names in the shipped GLB.
Map<String, String> resolveWardrobeSelection(
  Map<WardrobeSlot, String> selected,
) {
  const legacy = <String, String>{
    'short_hair': 'hair_short_messy',
    'long_hair': 'hair_bob',
    'curly_hair': 'hair_curls',
    'grower_hoodie': 'top_hoodie',
    'work_shirt': 'top_flannel',
    'botanical_tee': 'top_tshirt',
    'work_pants': 'bottom_cargo',
    'jeans': 'bottom_jeans',
    'shorts': 'bottom_shorts',
    'sneakers': 'shoes_sneakers',
    'boots': 'shoes_boots',
    'work_shoes': 'shoes_canvas',
    'glasses': 'acc_glasses',
    'leaf_print': 'print_leaf',
  };
  final resolved = <String, String>{
    for (final entry in selected.entries)
      entry.key.name: legacy[entry.value] ?? entry.value,
  };
  // The former cap accessory is a headwear mesh in the hair slot today.
  if (resolved['accessory'] == 'cap') {
    resolved
      ..remove('accessory')
      ..['hair'] = 'hat_cap';
  }
  return resolved;
}

/// Resolves gameplay action IDs to the closest authored Quaternius UAL clip.
@visibleForTesting
String resolveCharacterAnimationClip(
  String actionId,
  Set<String> availableClips, {
  double phase = 0,
}) {
  final normalizedPhase = phase.isFinite
      ? phase.clamp(0.0, 1.0).toDouble()
      : 0.0;
  final candidates = switch (actionId) {
    'turn' || 'face_target' => const ['face_target', 'interact'],
    'interact_reach' || 'use_tool' || 'place' => const ['interact', 'inspect'],
    'water' || 'water_plant' => const ['water_plant', 'pickup_table'],
    'plant_seed' || 'pickup_table' => const ['pickup_table', 'interact'],
    'harvest' || 'fixing_kneeling' => const ['harvest', 'fixing_kneeling'],
    'celebrate' || 'dance' => const ['celebrate', 'dance'],
    'wave' => const ['wave', 'idle_talking'],
    'wait' || 'waiting' || 'idle_talking' => const [
      'idle_talking',
      'idle',
    ],
    'idle_torch' => const ['idle_torch', 'idle'],
    'walk_formal' => const ['walk_formal', 'walk'],
    'jog' || 'run' => const ['jog', 'run', 'walk'],
    'crouch' || 'crouch_idle' => const ['crouch_idle', 'idle'],
    'crouch_walk' => const ['crouch_walk', 'walk'],
    'sit' || 'sit_enter' => const ['sit_enter', 'sit_idle', 'idle'],
    'sit_idle' || 'sit_talking' => const ['sit_idle', 'sit_talking', 'idle'],
    'sit_exit' => const ['sit_exit', 'idle'],
    'pickup' || 'pickup_table' => const ['pickup_table', 'interact'],
    'fixing' => const ['fixing_kneeling', 'inspect'],
    'push' || 'carry' => const ['push', 'interact'],
    'jump' => normalizedPhase < 0.22
        ? const ['jump_start', 'jump_loop']
        : normalizedPhase < 0.76
        ? const ['jump_loop', 'jump_land']
        : const ['jump_land', 'jump_loop'],
    'roll' => const ['roll', 'jump_land'],
    'drive' || 'driving' => const ['driving', 'sit_idle'],
    'swim' || 'swim_idle' => const ['swim_idle', 'idle'],
    'swim_fwd' => const ['swim_fwd', 'swim_idle'],
    _ => [actionId],
  };
  for (final candidate in candidates) {
    if (availableClips.contains(candidate)) return candidate;
  }
  if (availableClips.contains('idle')) return 'idle';
  return availableClips.isEmpty ? actionId : availableClips.first;
}

/// Chest badge position on the 100x220 painter canvas for [yawDegrees], or
/// `null` while the chest is turned away from the camera.
Offset? chestBadgeAnchor(double yawDegrees) {
  final radians = yawDegrees * math.pi / 180;
  if (math.cos(radians) < 0.2) return null;
  return Offset(50 + 9 * math.cos(radians) + 8 * math.sin(radians), 84);
}

/// Whether the view-space triangle [a], [b], [c] faces the fixed comic key
/// light (upper left, in front). The camera looks along the negative z axis.
bool isCelLit(GlbPosition a, GlbPosition b, GlbPosition c) {
  final ux = b.x - a.x;
  final uy = b.y - a.y;
  final uz = b.z - a.z;
  final vx = c.x - a.x;
  final vy = c.y - a.y;
  final vz = c.z - a.z;
  var nx = uy * vz - uz * vy;
  var ny = uz * vx - ux * vz;
  var nz = ux * vy - uy * vx;
  // Shade both windings like the side that is turned towards the camera.
  if (nz < 0) {
    nx = -nx;
    ny = -ny;
    nz = -nz;
  }
  final length = math.sqrt(nx * nx + ny * ny + nz * nz);
  if (length == 0) return true;
  return (-0.45 * nx + 0.65 * ny + 0.61 * nz) / length >= 0.35;
}

/// Aligns the lowest projected vertex with the renderer's ground line.
@visibleForTesting
double characterGroundOffsetY({
  required double maxY,
  required double fitScale,
}) => 207 - maxY * fitScale;

/// Whether the 2D comic face overlay is visible for [yawDegrees].
@visibleForTesting
bool isComicFaceVisible(double yawDegrees) =>
    math.cos(yawDegrees * math.pi / 180) > -0.15;

/// Paints the modular humanoid with a projected comic-book 3D silhouette.
///
/// The painter deliberately has a deterministic vector fallback so scenes and
/// widget tests never depend on native 3D runtimes or platform views.
class Modular3DCharacterSprite extends StatefulWidget {
  /// Creates the modular character renderer.
  const Modular3DCharacterSprite({
    required this.appearance,
    this.animationActionId = 'idle',
    this.yawDegrees = 0,
    this.animationPhase = 0,
    super.key,
  });

  /// Wardrobe selection rendered by the painter.
  final CharacterAppearanceProfile appearance;

  /// Current animation action identifier.
  final String animationActionId;

  /// Projected character yaw in degrees.
  final double yawDegrees;

  /// Normalized animation phase.
  final double animationPhase;

  @override
  State<Modular3DCharacterSprite> createState() =>
      _Modular3DCharacterSpriteState();
}

class _Modular3DCharacterSpriteState extends State<Modular3DCharacterSprite> {
  late final Future<GlbCharacterModel?> _modelFuture;

  @override
  void initState() {
    super.initState();
    _modelFuture = _loadModel();
  }

  Future<GlbCharacterModel?> _loadModel() async {
    try {
      return await GlbCharacterModel.load();
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<GlbCharacterModel?>(
    future: _modelFuture,
    builder: (context, snapshot) => CustomPaint(
      painter: _HumanoidPainter(
        appearance: widget.appearance,
        action: widget.animationActionId,
        yaw: widget.yawDegrees,
        phase: widget.animationPhase,
        model: snapshot.data,
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class _HumanoidPainter extends CustomPainter {
  _HumanoidPainter({
    required this.appearance,
    required this.action,
    required this.yaw,
    required this.phase,
    required this.model,
  });

  final CharacterAppearanceProfile appearance;
  final String action;
  final double yaw;
  final double phase;
  final GlbCharacterModel? model;

  static const _outline = Color(0xFF2B211D);
  static const _seamInk = Color(0xFF3D2F29);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final loadedModel = model;
    if (loadedModel != null && _paintModel(canvas, size, loadedModel)) {
      return;
    }
    final scale = math.min(size.width / 100, size.height / 220).toDouble();
    final origin = Offset(
      (size.width - 100 * scale) / 2,
      size.height - 220 * scale,
    );
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    final shadow = Paint()..color = const Color(0x33000000);
    canvas.drawOval(const Rect.fromLTWH(17, 207, 66, 10), shadow);

    final stride = action == 'walk' || action == 'run'
        ? math.sin(phase * math.pi * 2) * (action == 'run' ? 13 : 7)
        : 0.0;
    final armLift = switch (action) {
      'wave' => -23.0,
      'celebrate' => -31.0,
      'inspect' => 9.0,
      'water_plant' => 19.0,
      _ => 0.0,
    };
    final selection = resolveWardrobeSelection(appearance.selectedItemIds);
    final feminine = appearance.bodyType == CharacterBodyType.female;
    final torso = Path()
      ..moveTo(feminine ? 34 : 30, 70)
      ..quadraticBezierTo(50, 62, feminine ? 66 : 70, 70)
      ..lineTo(feminine ? 73 : 78, 133)
      ..quadraticBezierTo(50, feminine ? 143 : 145, feminine ? 27 : 22, 133)
      ..close();
    _shape(canvas, torso, Color(appearance.topColor));
    final shorts = selection['bottom'] == 'bottom_shorts';
    final bottomHem = shorts ? 162.0 : 191.0;
    _shape(
      canvas,
      Path()
        ..moveTo(30, 130)
        ..lineTo(70, 130)
        ..lineTo(67, bottomHem)
        ..lineTo(53, bottomHem)
        ..lineTo(50, 151)
        ..lineTo(47, bottomHem)
        ..lineTo(33, bottomHem)
        ..close(),
      Color(appearance.bottomColor),
    );
    _limb(
      canvas,
      const Offset(34, 76),
      Offset(23 - armLift, 125),
      Color(appearance.skinTone),
      11,
    );
    _limb(
      canvas,
      const Offset(66, 76),
      Offset(77, 125 + armLift),
      Color(appearance.skinTone),
      11,
    );
    _limb(
      canvas,
      Offset(39, (shorts ? 157 : 183) + stride),
      const Offset(34, 207),
      Color(shorts ? appearance.skinTone : appearance.bottomColor),
      12,
    );
    _limb(
      canvas,
      Offset(61, (shorts ? 157 : 183) - stride),
      const Offset(66, 207),
      Color(shorts ? appearance.skinTone : appearance.bottomColor),
      12,
    );
    final topStyle = selection['top'] ?? 'top_hoodie';
    if (topStyle.contains('hoodie')) {
      _shape(
        canvas,
        Path()
          ..moveTo(37, 71)
          ..quadraticBezierTo(50, 57, 63, 71)
          ..lineTo(59, 83)
          ..lineTo(41, 83)
          ..close(),
        Color(appearance.topColor).withValues(alpha: 0.55),
      );
      canvas.drawLine(
        const Offset(47, 82),
        const Offset(47, 101),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.5,
      );
      canvas.drawLine(
        const Offset(53, 82),
        const Offset(53, 101),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(40, 112, 20, 12),
          const Radius.circular(3),
        ),
        Paint()..color = Color(appearance.accentColor).withValues(alpha: 0.5),
      );
    } else if (topStyle == 'top_flannel') {
      canvas.drawLine(
        const Offset(50, 76),
        const Offset(50, 130),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.5,
      );
      for (final y in const [91.0, 105.0, 119.0]) {
        canvas.drawCircle(Offset(50, y), 1.5, Paint()..color = _outline);
      }
    }
    _shape(
      canvas,
      Path()
        ..moveTo(26, 203)
        ..quadraticBezierTo(35, 198, 44, 205)
        ..lineTo(45, 214)
        ..lineTo(22, 214)
        ..close(),
      Color(appearance.shoeColor),
    );
    _shape(
      canvas,
      Path()
        ..moveTo(56, 205)
        ..quadraticBezierTo(65, 198, 75, 203)
        ..lineTo(79, 214)
        ..lineTo(55, 214)
        ..close(),
      Color(appearance.shoeColor),
    );

    final head = RRect.fromRectAndRadius(
      const Rect.fromLTWH(32, 12, 36, 48),
      const Radius.circular(17),
    );
    _rounded(canvas, head, Color(appearance.skinTone));
    final hairStyle = selection['hair'] ?? 'hair_short_messy';
    final longHair = hairStyle == 'hair_bob';
    final hair = Path()
      ..moveTo(longHair ? 25 : 30, 39)
      ..quadraticBezierTo(25, 4, 50, 5)
      ..quadraticBezierTo(76, 5, longHair ? 75 : 70, 39)
      ..lineTo(longHair ? 73 : 64, longHair ? 69 : 24)
      ..quadraticBezierTo(48, 34, 35, 23)
      ..lineTo(longHair ? 27 : 30, longHair ? 66 : 39)
      ..close();
    _shape(canvas, hair, Color(appearance.hairColor));
    if (hairStyle == 'hair_curls') {
      for (final point in const [
        Offset(34, 14),
        Offset(43, 7),
        Offset(53, 6),
        Offset(63, 12),
        Offset(69, 22),
      ]) {
        canvas.drawCircle(
          point,
          6,
          Paint()..color = Color(appearance.hairColor),
        );
        canvas.drawCircle(
          point,
          6,
          Paint()
            ..color = _outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
    final facing = math.sin(yaw * math.pi / 180).clamp(-1.0, 1.0).toDouble();
    final eyeX = 45.5 + facing * 4.5;
    final blushPaint = Paint()
      ..color = Color.lerp(
        Color(appearance.skinTone),
        const Color(0xFFE07062),
        0.24,
      )!;
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(eyeX - 1, 45), width: 6, height: 3),
        blushPaint,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(eyeX + 12, 45), width: 6, height: 3),
        blushPaint,
      );
    final browPaint = Paint()
      ..color = Color.lerp(Color(appearance.hairColor), _outline, 0.5)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final lidPaint = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final cx in [eyeX, eyeX + 11]) {
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(cx, 38.5), width: 5.2, height: 5.6),
          Paint()..color = const Color(0xFFFFFDF9),
        )
        ..drawCircle(
          Offset(cx + facing * 0.6, 38.5),
          1.8,
          Paint()..color = _outline,
        )
        ..drawCircle(
          Offset(cx + facing * 0.6 - 0.6, 37.8),
          0.65,
          Paint()..color = Colors.white,
        )
        ..drawArc(
          Rect.fromCenter(center: Offset(cx, 38.5), width: 5.6, height: 5.8),
          math.pi * 1.1,
          math.pi * 0.8,
          false,
          lidPaint,
        )
        ..drawLine(Offset(cx - 2.6, 33.4), Offset(cx + 2.6, 33), browPaint);
    }
    final nosePath = Path()
      ..moveTo(eyeX + 5.6, 40.5)
      ..quadraticBezierTo(eyeX + 6.4, 43.4, eyeX + 5, 44.2);
    canvas.drawPath(nosePath, lidPaint);
    final smilePath = Path()
      ..moveTo(eyeX + 1.8, 48.2)
      ..quadraticBezierTo(eyeX + 5.5, 51.2, eyeX + 9.2, 48.2);
    canvas.drawPath(smilePath, lidPaint);

    if (hairStyle == 'hat_cap') {
      _shape(
        canvas,
        Path()
          ..moveTo(29, 22)
          ..quadraticBezierTo(50, -1, 71, 22)
          ..lineTo(73, 29)
          ..quadraticBezierTo(50, 23, 27, 29)
          ..close(),
        Color(appearance.accentColor),
      );
    }
    if (selection['accessory'] == 'acc_glasses') {
      final lensPaint = Paint()..color = const Color(0x45CFE8F7);
      final glasses = Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      final leftLens = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(eyeX, 38.5), width: 9.6, height: 8.2),
        const Radius.circular(3),
      );
      final rightLens = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(eyeX + 11, 38.5),
          width: 9.6,
          height: 8.2,
        ),
        const Radius.circular(3),
      );
      canvas
        ..drawRRect(leftLens, lensPaint)
        ..drawRRect(rightLens, lensPaint)
        ..drawRRect(leftLens, glasses)
        ..drawRRect(rightLens, glasses)
        ..drawLine(Offset(eyeX + 4.8, 38), Offset(eyeX + 6.2, 38), glasses);
    }
    if (selection['shirtPrint'] == 'print_leaf') {
      final printPaint = Paint()..color = Color(appearance.accentColor);
      canvas.drawOval(const Rect.fromLTWH(43, 91, 8, 15), printPaint);
      canvas.drawLine(
        const Offset(47, 92),
        const Offset(47, 108),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.2,
      );
    }
    _paintSelectedBadge(canvas);
    canvas.restore();
  }

  Color _primitiveColor(GlbCharacterPrimitive primitive) {
    final materialName = primitive.materialName?.toLowerCase() ?? '';
    // Keep the open jacket casual over a cream undershirt instead of a formal tie.
    final treatAsTrim =
        materialName.startsWith('trim_') ||
        materialName == 'ink_top_open_jacket';
    if (!treatAsTrim &&
        (materialName.startsWith('face_ink') ||
            materialName.startsWith('ink_'))) {
      return _outline;
    }
    if (materialName.startsWith('skin')) {
      return Color(appearance.skinTone);
    }
    if (treatAsTrim) {
      return switch (primitive.wardrobeSlot) {
        'shoes' => const Color(0xFFF5F1E8),
        'top' => Color.lerp(
          Color(appearance.topColor),
          const Color(0xFFF7F3EA),
          0.80,
        )!,
        'bottom' => Color.lerp(
          Color(appearance.bottomColor),
          const Color(0xFF252126),
          0.22,
        )!,
        'hair' => Color(appearance.accentColor),
        _ => const Color(0xFFE9E1D2),
      };
    }
    return switch (primitive.wardrobeSlot) {
      'hair' => Color(appearance.hairColor),
      'top' => Color(appearance.topColor),
      'bottom' => Color(appearance.bottomColor),
      'shoes' => Color(appearance.shoeColor),
      'accessory' ||
      'chestBadge' ||
      'shirtPrint' => Color(appearance.accentColor),
      _ => Color(appearance.skinTone),
    };
  }

  bool _paintModel(Canvas canvas, Size size, GlbCharacterModel loadedModel) {
    final selected = resolveWardrobeSelection(appearance.selectedItemIds);
    final primitives = loadedModel.primitives
        .where((primitive) {
          if (primitive.name.startsWith('body_male')) {
            return appearance.bodyType == CharacterBodyType.male;
          }
          if (primitive.name.startsWith('body_female')) {
            return appearance.bodyType == CharacterBodyType.female;
          }
          return primitive.isVisibleFor(selected);
        })
        .where((primitive) => primitive.positions.length <= 65535)
        .where(
          (primitive) => primitive.indices.every(
            (index) => index >= 0 && index < primitive.positions.length,
          ),
        )
        .toList(growable: false);
    if (primitives.isEmpty) return false;

    final projectedByPrimitive = <GlbCharacterPrimitive, List<GlbPosition>>{};
    final rotatedByPrimitive = <GlbCharacterPrimitive, List<GlbPosition>>{};
    final projectedAll = <GlbPosition>[];
    final headSkinPoints = <GlbPosition>[];
    final faceAnchorPoints = <GlbPosition>[];
    final cosine = math.cos(yaw * math.pi / 180);
    final sine = math.sin(yaw * math.pi / 180);
    final feminine = appearance.bodyType == CharacterBodyType.female;
    const cameraDistance = 4.0;
    const focalLength = 360.0;
    const cameraTargetY = 0.96;

    GlbPosition projectRaw(double px, double py, double pz) {
      final rotatedX = px * cosine + pz * sine;
      final rotatedZ = -px * sine + pz * cosine;
      final depth = (cameraDistance - rotatedZ).clamp(0.5, 20.0).toDouble();
      final screenX = 50 + rotatedX * focalLength / depth;
      final screenY = 110 - (py - cameraTargetY) * focalLength / depth;
      return GlbPosition(screenX, screenY, depth);
    }

    for (final primitive in primitives) {
      final clipAction = resolveCharacterAnimationClip(
        action,
        loadedModel.animationNames,
        phase: phase,
      );
      final posed = loadedModel.posePositions(primitive, clipAction, phase);
      final projected = <GlbPosition>[];
      final rotated = <GlbPosition>[];
      final slot = primitive.wardrobeSlot;
      final materialName = primitive.materialName?.toLowerCase() ?? '';
      final isBodyHead = primitive.name.startsWith('body_');
      final isFaceInk = materialName.startsWith('face_ink');
      final isGlassesMesh = primitive.name.contains('glasses');
      final isHeadGroup = isBodyHead || slot == 'hair' || isGlassesMesh;
      final shapeBody = feminine && (slot == 'top' || slot == 'bottom');
      for (final raw in posed) {
        var px = raw.x;
        var py = raw.y;
        var pz = raw.z;
        if (isHeadGroup) {
          // Subtle comic head-to-body ratio boost (~6.3 heads tall).
          const pivotY = 1.56;
          const pivotZ = 0.04;
          const headBoost = 1.09;
          px *= headBoost;
          py = pivotY + (py - pivotY) * headBoost;
          pz = pivotZ + (pz - pivotZ) * headBoost;
        }
        if (shapeBody) {
          // Subtle feminine shoulder/waist taper while keeping limb joints aligned.
          if (py > 1.24 && px.abs() < 0.24) {
            px *= 0.90;
          } else if (py >= 0.98 && py <= 1.24) {
            px *= 0.87;
          }
        }
        if (isFaceInk) {
          faceAnchorPoints.add(GlbPosition(px, py, pz));
        } else if (isBodyHead && materialName.startsWith('skin')) {
          headSkinPoints.add(GlbPosition(px, py, pz));
        }
        final rotatedX = px * cosine + pz * sine;
        final rotatedZ = -px * sine + pz * cosine;
        final proj = projectRaw(px, py, pz);
        rotated.add(GlbPosition(rotatedX, py, rotatedZ));
        projected.add(proj);
        if (!isFaceInk && !isGlassesMesh) {
          projectedAll.add(proj);
        }
      }
      projectedByPrimitive[primitive] = projected;
      rotatedByPrimitive[primitive] = rotated;
    }
    if (projectedAll.isEmpty) return false;
    final minX = projectedAll
        .map((point) => point.x)
        .reduce((a, b) => a < b ? a : b);
    final maxX = projectedAll
        .map((point) => point.x)
        .reduce((a, b) => a > b ? a : b);
    final minY = projectedAll
        .map((point) => point.y)
        .reduce((a, b) => a < b ? a : b);
    final maxY = projectedAll
        .map((point) => point.y)
        .reduce((a, b) => a > b ? a : b);
    final rangeX = (maxX - minX).clamp(0.0001, double.infinity).toDouble();
    final rangeY = (maxY - minY).clamp(0.0001, double.infinity).toDouble();
    final fitScale = math.min(72 / rangeX, 192 / rangeY).toDouble();
    final offsetX = 50 - (minX + maxX) * 0.5 * fitScale;
    final offsetY = characterGroundOffsetY(maxY: maxY, fitScale: fitScale);
    final scale = math.min(size.width / 100, size.height / 220).toDouble();
    final origin = Offset(
      (size.width - 100 * scale) / 2,
      size.height - 220 * scale,
    );
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    canvas.drawOval(
      const Rect.fromLTWH(18, 207, 64, 9),
      Paint()..color = const Color(0x2E2B211D),
    );

    final headBounds = _computeHeadBounds(headSkinPoints, faceAnchorPoints);
    final allTriangles = <_ProjectedTriangle>[];
    final inkHalfWidth = (1.08 * fitScale).clamp(0.75, 1.30).toDouble();
    final seamHalfWidth = inkHalfWidth * 0.56;
    final creaseHalfWidth = inkHalfWidth * 0.36;
    const lightX = -0.42;
    const lightY = 0.56;
    const lightZ = 0.71;

    for (final primitive in primitives) {
      final materialName = primitive.materialName?.toLowerCase() ?? '';
      // Replace low-poly eye smudges and solid glasses blocks with 2D comic art.
      if (materialName.startsWith('face_ink') ||
          primitive.name.contains('glasses')) {
        continue;
      }
      final projected = projectedByPrimitive[primitive]!;
      final rotated = rotatedByPrimitive[primitive]!;
      final points = <Offset>[
        for (final point in projected)
          Offset(point.x * fitScale + offsetX, point.y * fitScale + offsetY),
      ];
      final isTieAsTrim = materialName == 'ink_top_open_jacket';
      final isOpenJacketTrim = materialName == 'trim_top_open_jacket';
      final isInk = materialName.startsWith('ink_') && !isTieAsTrim;
      final isSkin = materialName.startsWith('skin');
      final isBodyHead = primitive.name.startsWith('body_');
      final isHair = primitive.wardrobeSlot == 'hair';
      final color = _primitiveColor(primitive);
      final sheenColor = isInk
          ? color
          : isHair
          ? Color.lerp(color, const Color(0xFFFFF4DA), 0.18)!
          : Color.lerp(color, const Color(0xFFFFFCF5), 0.08)!;
      final litColor = isInk
          ? color
          : Color.lerp(color, const Color(0xFFFFFBF4), 0.03)!;
      final shadeColor = isInk
          ? color
          : isSkin
          ? Color.lerp(color, const Color(0xFF7C4434), 0.13)!
          : isHair
          ? Color.lerp(color, const Color(0xFF2B1F1B), 0.20)!
          : Color.lerp(color, const Color(0xFF28202B), 0.19)!;
      final celThreshold = isSkin ? 0.12 : 0.26;

      final indices = primitive.indices;
      final triCount = indices.length ~/ 3;
      final frontFacing = List<bool>.filled(triCount, false);
      final normals = _computeSmoothNormals(
        rotated,
        indices,
        primitive.weldedVertexIds,
        primitive.weldedVertexCount,
      );

      for (var tri = 0; tri < triCount; tri++) {
        final base = tri * 3;
        final a = indices[base];
        final b = indices[base + 1];
        final c = indices[base + 2];
        final pa = points[a];
        final pb = points[b];
        final pc = points[c];
        // In screen coordinates (+X right, +Y down), outward CCW glTF faces have
        // negative 2D signed area.
        final cross2d =
            (pb.dx - pa.dx) * (pc.dy - pa.dy) -
            (pb.dy - pa.dy) * (pc.dx - pa.dx);
        final isFront = cross2d < 0;
        frontFacing[tri] = isFront;
        if (!isFront) continue;
        final avgDepth = (projected[a].z + projected[b].z + projected[c].z) / 3;
        final dot = _smoothLightDot(
          normals,
          primitive.weldedVertexIds,
          a,
          b,
          c,
          lightX,
          lightY,
          lightZ,
        );
        final faceColor = isHair && dot >= 0.78
            ? sheenColor
            : dot >= celThreshold
            ? litColor
            : shadeColor;
        allTriangles.add(_ProjectedTriangle(pa, pb, pc, avgDepth, faceColor));
      }

      void emitInkSegment(
        int vA,
        int vB,
        double halfWidth,
        double depthBias,
        Color inkColor,
      ) {
        final pA = points[vA];
        final pB = points[vB];
        final dx = pB.dx - pA.dx;
        final dy = pB.dy - pA.dy;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len < 0.20) return;
        final ux = dx / len;
        final uy = dy / len;
        final nx = -uy * halfWidth;
        final ny = ux * halfWidth;
        // Extend ends slightly so adjacent Ligne-Claire strokes meet without notches.
        final cap = halfWidth * 0.52;
        final ax = pA.dx - ux * cap;
        final ay = pA.dy - uy * cap;
        final bx = pB.dx + ux * cap;
        final by = pB.dy + uy * cap;
        final q0 = Offset(ax + nx, ay + ny);
        final q1 = Offset(ax - nx, ay - ny);
        final q2 = Offset(bx - nx, by - ny);
        final q3 = Offset(bx + nx, by + ny);
        final edgeDepth = (projected[vA].z + projected[vB].z) * 0.5 + depthBias;
        allTriangles
          ..add(_ProjectedTriangle(q0, q1, q2, edgeDepth, inkColor))
          ..add(_ProjectedTriangle(q0, q2, q3, edgeDepth, inkColor));
      }

      if (primitive.edgeAdjacency.isNotEmpty) {
        final drawGarmentSeams =
            !isSkin && !isHair && !isTieAsTrim && !isOpenJacketTrim;
        for (final edge in primitive.edgeAdjacency) {
          if (edge.triA >= triCount) continue;
          if (edge.triB < 0) {
            if (frontFacing[edge.triA] && drawGarmentSeams) {
              emitInkSegment(edge.vA, edge.vB, seamHalfWidth, -0.008, _outline);
            }
            continue;
          }
          if (edge.triB >= triCount) continue;
          if (frontFacing[edge.triA] != frontFacing[edge.triB]) {
            if (isBodyHead &&
                headBounds != null &&
                _isInteriorFaceSilhouette(
                  rotated[edge.vA],
                  rotated[edge.vB],
                  headBounds,
                  cosine,
                  sine,
                )) {
              continue;
            }
            emitInkSegment(edge.vA, edge.vB, inkHalfWidth, 0.015, _outline);
          } else if (frontFacing[edge.triA] &&
              frontFacing[edge.triB] &&
              drawGarmentSeams) {
            final na = normals.triangleNormals[edge.triA];
            final nb = normals.triangleNormals[edge.triB];
            final normalDot = na.x * nb.x + na.y * nb.y + na.z * nb.z;
            if (normalDot < 0.12) {
              emitInkSegment(
                edge.vA,
                edge.vB,
                creaseHalfWidth,
                -0.004,
                _seamInk,
              );
            }
          }
        }
      }
    }

    // Global painter's sort prevents body/clothing clipping across meshes.
    allTriangles.sort((a, b) => b.depth.compareTo(a.depth));
    if (allTriangles.isNotEmpty) {
      final facePoints = <Offset>[];
      final faceColors = <Color>[];
      for (final tri in allTriangles) {
        facePoints
          ..add(tri.a)
          ..add(tri.b)
          ..add(tri.c);
        faceColors
          ..add(tri.color)
          ..add(tri.color)
          ..add(tri.color);
      }
      canvas.drawVertices(
        ui.Vertices(ui.VertexMode.triangles, facePoints, colors: faceColors),
        ui.BlendMode.srcOver,
        Paint(),
      );
    }

    if (headBounds != null && isComicFaceVisible(yaw)) {
      _paintComicFace(
        canvas: canvas,
        bounds: headBounds,
        cosine: cosine,
        sine: sine,
        feminine: feminine,
        hasGlasses: selected['accessory'] == 'acc_glasses',
        projectToCanvas: (x, y, z) {
          final p = projectRaw(x, y, z);
          return Offset(p.x * fitScale + offsetX, p.y * fitScale + offsetY);
        },
      );
    }

    _paintSelectedBadge(canvas);
    canvas.restore();
    return true;
  }

  _HeadFaceBounds? _computeHeadBounds(
    List<GlbPosition> headSkinPoints,
    List<GlbPosition> faceAnchorPoints,
  ) {
    if (headSkinPoints.isEmpty) return null;
    var minX = headSkinPoints.first.x;
    var maxX = headSkinPoints.first.x;
    var minY = headSkinPoints.first.y;
    var maxY = headSkinPoints.first.y;
    var minZ = headSkinPoints.first.z;
    var maxZ = headSkinPoints.first.z;
    for (final point in headSkinPoints) {
      if (point.x < minX) minX = point.x;
      if (point.x > maxX) maxX = point.x;
      if (point.y < minY) minY = point.y;
      if (point.y > maxY) maxY = point.y;
      if (point.z < minZ) minZ = point.z;
      if (point.z > maxZ) maxZ = point.z;
    }
    final width = (maxX - minX).clamp(0.15, 0.45).toDouble();
    final height = (maxY - minY).clamp(0.22, 0.55).toDouble();
    final centerX = (minX + maxX) * 0.5;
    final centerZ = (minZ + maxZ) * 0.5;
    double eyeY;
    double browY;
    double faceZ;
    if (faceAnchorPoints.isNotEmpty) {
      var faceMinY = faceAnchorPoints.first.y;
      var faceMaxY = faceAnchorPoints.first.y;
      var faceMaxZ = faceAnchorPoints.first.z;
      for (final point in faceAnchorPoints) {
        if (point.y < faceMinY) faceMinY = point.y;
        if (point.y > faceMaxY) faceMaxY = point.y;
        if (point.z > faceMaxZ) faceMaxZ = point.z;
      }
      eyeY = faceMinY + (faceMaxY - faceMinY) * 0.34;
      browY = faceMaxY + 0.008;
      faceZ = faceMaxZ;
    } else {
      eyeY = minY + height * 0.54;
      browY = eyeY + height * 0.11;
      faceZ = maxZ - 0.015;
    }
    return _HeadFaceBounds(
      centerX: centerX,
      centerZ: centerZ,
      width: width,
      height: height,
      eyeY: eyeY,
      browY: browY,
      faceZ: faceZ,
    );
  }

  /// Filters out tiny internal nostril/lip silhouette loops on the front face
  /// while keeping the crisp outer head, chin, ear, and jawline silhouette.
  bool _isInteriorFaceSilhouette(
    GlbPosition a,
    GlbPosition b,
    _HeadFaceBounds bounds,
    double cosine,
    double sine,
  ) {
    if (cosine < 0.35) return false;
    final midX = (a.x + b.x) * 0.5;
    final midY = (a.y + b.y) * 0.5;
    final midZ = (a.z + b.z) * 0.5;
    // Un-rotate into head-local space so front-face filtering works at 3/4 yaw.
    final localX = midX * cosine - midZ * sine;
    final localZ = midX * sine + midZ * cosine;
    final inFront = localZ > bounds.centerZ + 0.045;
    final withinCheeks = (localX - bounds.centerX).abs() < bounds.width * 0.36;
    final inFaceBand =
        midY >= bounds.eyeY - bounds.height * 0.30 &&
        midY <= bounds.browY + bounds.height * 0.08;
    return inFront && withinCheeks && inFaceBand;
  }

  void _paintComicFace({
    required Canvas canvas,
    required _HeadFaceBounds bounds,
    required double cosine,
    required double sine,
    required bool feminine,
    required bool hasGlasses,
    required Offset Function(double x, double y, double z) projectToCanvas,
  }) {
    final pTop = projectToCanvas(
      bounds.centerX,
      bounds.eyeY + bounds.height * 0.10,
      bounds.faceZ,
    );
    final pBot = projectToCanvas(
      bounds.centerX,
      bounds.eyeY - bounds.height * 0.10,
      bounds.faceZ,
    );
    final unit = ((pBot.dy - pTop.dy).abs() / 0.20 * 0.044)
        .clamp(0.8, 3.2)
        .toDouble();
    final eyeSeparation = bounds.width * 0.20;
    final foreshort = (cosine * 0.80 + 0.26).clamp(0.46, 1.0).toDouble();
    final thinStroke = (unit * 0.32).clamp(0.55, 1.15).toDouble();
    final mediumStroke = (unit * 0.44).clamp(0.75, 1.45).toDouble();

    final skinColor = Color(appearance.skinTone);
    final hairColor = Color(appearance.hairColor);
    final browPaint = Paint()
      ..color = Color.lerp(hairColor, _outline, 0.50)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = mediumStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final blushPaint = Paint()
      ..color = Color.lerp(skinColor, const Color(0xFFE07062), 0.20)!;
    final scleraPaint = Paint()..color = const Color(0xFFFFFDF9);
    final irisPaint = Paint()..color = const Color(0xFF36251E);
    final catchlightPaint = Paint()..color = Colors.white;
    final lidPaint = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = feminine ? mediumStroke : thinStroke
      ..strokeCap = StrokeCap.round;

    final happyClosedEyes =
        action == 'celebrate' && math.sin(phase * math.pi * 2) > 0.25;
    final eyeCenters = <int, Offset>{};

    for (final side in const [-1, 1]) {
      final visibility = cosine + side * sine * 0.42;
      if (visibility < 0.12) continue;
      final ex = bounds.centerX + side * eyeSeparation;
      final ez = bounds.faceZ - 0.022;
      final center = projectToCanvas(ex, bounds.eyeY, ez);
      eyeCenters[side] = center;
      final rx = unit * (feminine ? 0.88 : 0.80) * foreshort;
      final ry = unit * (feminine ? 0.96 : 0.84);

      final blushCenter = projectToCanvas(
        bounds.centerX + side * eyeSeparation * 1.18,
        bounds.eyeY - bounds.height * 0.115,
        ez - 0.006,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: blushCenter,
          width: unit * 1.56 * foreshort,
          height: unit * 0.84,
        ),
        blushPaint,
      );

      if (happyClosedEyes) {
        final happyArc = Path()
          ..moveTo(center.dx - rx, center.dy + ry * 0.18)
          ..quadraticBezierTo(
            center.dx,
            center.dy - ry * 0.72,
            center.dx + rx,
            center.dy + ry * 0.18,
          );
        canvas.drawPath(happyArc, lidPaint);
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
          scleraPaint,
        );
        final irx = rx * 0.62;
        final iry = ry * 0.68;
        final gazeX = sine * rx * 0.16;
        final irisCenter = Offset(center.dx + gazeX, center.dy);
        canvas
          ..drawOval(
            Rect.fromCenter(
              center: irisCenter,
              width: irx * 2,
              height: iry * 2,
            ),
            irisPaint,
          )
          ..drawCircle(
            Offset(irisCenter.dx - irx * 0.36, irisCenter.dy - iry * 0.34),
            (unit * 0.24).clamp(0.45, 0.95).toDouble(),
            catchlightPaint,
          )
          ..drawArc(
            Rect.fromCenter(
              center: center,
              width: rx * 2.18,
              height: ry * 2.14,
            ),
            math.pi * 1.08,
            math.pi * 0.84,
            false,
            lidPaint,
          );
      }

      final browLift = action == 'wave' || action == 'celebrate' ? 0.005 : 0.0;
      final browIn = projectToCanvas(
        ex - side * eyeSeparation * 0.36,
        bounds.browY - 0.003 + browLift,
        ez + 0.004,
      );
      final browMid = projectToCanvas(
        ex,
        bounds.browY + 0.004 + browLift,
        ez + 0.006,
      );
      final browOut = projectToCanvas(
        ex + side * eyeSeparation * 0.42,
        bounds.browY - 0.005 + browLift,
        ez,
      );
      final browPath = Path()
        ..moveTo(browIn.dx, browIn.dy)
        ..quadraticBezierTo(browMid.dx, browMid.dy, browOut.dx, browOut.dy);
      canvas.drawPath(browPath, browPaint);
    }

    // Subtle curved Ligne-Claire nose (profile outline handles pure side views).
    if (cosine > 0.24) {
      final nosePaint = Paint()
        ..color = Color.lerp(skinColor, _outline, 0.72)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = thinStroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final nTop = projectToCanvas(
        bounds.centerX,
        bounds.eyeY - bounds.height * 0.03,
        bounds.faceZ,
      );
      final nTip = projectToCanvas(
        bounds.centerX,
        bounds.eyeY - bounds.height * 0.105,
        bounds.faceZ + 0.009,
      );
      final nUnder = projectToCanvas(
        bounds.centerX + (sine >= 0 ? -0.008 : 0.008),
        bounds.eyeY - bounds.height * 0.125,
        bounds.faceZ + 0.001,
      );
      final nosePath = Path()
        ..moveTo(nTop.dx, nTop.dy)
        ..quadraticBezierTo(nTip.dx, nTip.dy, nUnder.dx, nUnder.dy);
      canvas.drawPath(nosePath, nosePaint);
    }

    // Expressive comic mouth matching the active character animation.
    final mouthY = bounds.eyeY - bounds.height * 0.215;
    final mLeft = projectToCanvas(
      bounds.centerX - bounds.width * 0.145,
      mouthY + 0.005,
      bounds.faceZ - 0.008,
    );
    final mMid = projectToCanvas(
      bounds.centerX,
      mouthY - 0.005,
      bounds.faceZ - 0.001,
    );
    final mRight = projectToCanvas(
      bounds.centerX + bounds.width * 0.145,
      mouthY + 0.005,
      bounds.faceZ - 0.008,
    );
    final mouthStroke = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = mediumStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (action == 'wave' || action == 'celebrate') {
      final mBot = projectToCanvas(
        bounds.centerX,
        mouthY - 0.019,
        bounds.faceZ - 0.001,
      );
      final grin = Path()
        ..moveTo(mLeft.dx, mLeft.dy)
        ..quadraticBezierTo(mMid.dx, mMid.dy, mRight.dx, mRight.dy)
        ..quadraticBezierTo(mBot.dx, mBot.dy, mLeft.dx, mLeft.dy)
        ..close();
      canvas
        ..drawPath(grin, Paint()..color = const Color(0xFFFFFAF6))
        ..drawPath(grin, mouthStroke..strokeWidth = thinStroke);
    } else if (action == 'inspect' || action == 'water_plant') {
      final focusCenter = projectToCanvas(
        bounds.centerX,
        mouthY - 0.004,
        bounds.faceZ - 0.002,
      );
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: focusCenter,
            width: unit * 1.15 * foreshort,
            height: unit * 0.90,
          ),
          Paint()..color = const Color(0xFFD98778),
        )
        ..drawOval(
          Rect.fromCenter(
            center: focusCenter,
            width: unit * 1.15 * foreshort,
            height: unit * 0.90,
          ),
          mouthStroke..strokeWidth = thinStroke,
        );
    } else {
      final smile = Path()
        ..moveTo(mLeft.dx, mLeft.dy)
        ..quadraticBezierTo(mMid.dx, mMid.dy, mRight.dx, mRight.dy);
      canvas.drawPath(smile, mouthStroke);
    }

    if (hasGlasses && eyeCenters.isNotEmpty) {
      final lensFill = Paint()..color = const Color(0x45CFE8F7);
      final lensGlint = Paint()
        ..color = const Color(0xAAFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = thinStroke
        ..strokeCap = StrokeCap.round;
      final framePaint = Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = mediumStroke
        ..strokeJoin = StrokeJoin.round;
      final gw = unit * 1.48 * foreshort;
      final gh = unit * 1.14;
      final radius = Radius.circular(unit * 0.36);
      for (final side in const [-1, 1]) {
        if (!eyeCenters.containsKey(side)) continue;
        final gc = projectToCanvas(
          bounds.centerX + side * eyeSeparation,
          bounds.eyeY,
          bounds.faceZ + 0.008,
        );
        final lens = RRect.fromRectAndRadius(
          Rect.fromCenter(center: gc, width: gw * 2, height: gh * 2),
          radius,
        );
        canvas
          ..drawRRect(lens, lensFill)
          ..drawLine(
            Offset(gc.dx - gw * 0.45, gc.dy - gh * 0.48),
            Offset(gc.dx - gw * 0.12, gc.dy - gh * 0.15),
            lensGlint,
          )
          ..drawRRect(lens, framePaint);
      }
      if (cosine > 0.28 &&
          eyeCenters.containsKey(-1) &&
          eyeCenters.containsKey(1)) {
        final gLeft = projectToCanvas(
          bounds.centerX - eyeSeparation,
          bounds.eyeY,
          bounds.faceZ + 0.008,
        );
        final gRight = projectToCanvas(
          bounds.centerX + eyeSeparation,
          bounds.eyeY,
          bounds.faceZ + 0.008,
        );
        final leftInner = gLeft.dx < gRight.dx ? gLeft.dx + gw : gLeft.dx - gw;
        final rightInner = gLeft.dx < gRight.dx
            ? gRight.dx - gw
            : gRight.dx + gw;
        canvas.drawLine(
          Offset(leftInner, (gLeft.dy + gRight.dy) * 0.5 - unit * 0.10),
          Offset(rightInner, (gLeft.dy + gRight.dy) * 0.5 - unit * 0.10),
          framePaint,
        );
      }
    }
  }

  _SmoothNormals _computeSmoothNormals(
    List<GlbPosition> rotated,
    List<int> indices,
    List<int> weldedIds,
    int weldedCount,
  ) {
    final triCount = indices.length ~/ 3;
    final triNormals = List<GlbPosition>.filled(
      triCount,
      const GlbPosition(0, 0, 1),
    );
    final useWelded = weldedCount > 0 && weldedIds.length == rotated.length;
    final count = useWelded ? weldedCount : rotated.length;
    final accX = List<double>.filled(count, 0);
    final accY = List<double>.filled(count, 0);
    final accZ = List<double>.filled(count, 0);
    for (var tri = 0; tri < triCount; tri++) {
      final base = tri * 3;
      final a = indices[base];
      final b = indices[base + 1];
      final c = indices[base + 2];
      final pa = rotated[a];
      final pb = rotated[b];
      final pc = rotated[c];
      final ux = pb.x - pa.x;
      final uy = pb.y - pa.y;
      final uz = pb.z - pa.z;
      final vx = pc.x - pa.x;
      final vy = pc.y - pa.y;
      final vz = pc.z - pa.z;
      final fx = uy * vz - uz * vy;
      final fy = uz * vx - ux * vz;
      final fz = ux * vy - uy * vx;
      final len = math.sqrt(fx * fx + fy * fy + fz * fz);
      if (len > 1e-9) {
        triNormals[tri] = GlbPosition(fx / len, fy / len, fz / len);
      }
      final wa = useWelded ? weldedIds[a] : a;
      final wb = useWelded ? weldedIds[b] : b;
      final wc = useWelded ? weldedIds[c] : c;
      accX[wa] += fx;
      accY[wa] += fy;
      accZ[wa] += fz;
      accX[wb] += fx;
      accY[wb] += fy;
      accZ[wb] += fz;
      accX[wc] += fx;
      accY[wc] += fy;
      accZ[wc] += fz;
    }
    final vertexNormals = List<GlbPosition>.generate(count, (index) {
      final nx = accX[index];
      final ny = accY[index];
      final nz = accZ[index];
      final len = math.sqrt(nx * nx + ny * ny + nz * nz);
      return len > 1e-9
          ? GlbPosition(nx / len, ny / len, nz / len)
          : const GlbPosition(0, 0, 1);
    }, growable: false);
    return _SmoothNormals(vertexNormals, triNormals);
  }

  double _smoothLightDot(
    _SmoothNormals normals,
    List<int> weldedIds,
    int a,
    int b,
    int c,
    double lightX,
    double lightY,
    double lightZ,
  ) {
    final useWelded =
        weldedIds.length > a &&
        weldedIds.length > b &&
        weldedIds.length > c &&
        normals.vertexNormals.length > weldedIds[a] &&
        normals.vertexNormals.length > weldedIds[b] &&
        normals.vertexNormals.length > weldedIds[c];
    final na = normals.vertexNormals[useWelded ? weldedIds[a] : a];
    final nb = normals.vertexNormals[useWelded ? weldedIds[b] : b];
    final nc = normals.vertexNormals[useWelded ? weldedIds[c] : c];
    final nx = na.x + nb.x + nc.x;
    final ny = na.y + nb.y + nc.y;
    final nz = na.z + nb.z + nc.z;
    final len = math.sqrt(nx * nx + ny * ny + nz * nz);
    if (len <= 1e-9) return 0.5;
    return (lightX * nx + lightY * ny + lightZ * nz) / len;
  }

  void _paintSelectedBadge(Canvas canvas) {
    final badgeId =
        appearance.chestBadgeId ??
        appearance.selectedItemIds[WardrobeSlot.chestBadge];
    final anchor = chestBadgeAnchor(yaw);
    if (badgeId != null && anchor != null) {
      _paintBadge(canvas, anchor, badgeId);
    }
  }

  void _paintBadge(Canvas canvas, Offset center, String badgeId) {
    final shield = Path()
      ..moveTo(center.dx, center.dy - 8)
      ..lineTo(center.dx + 7, center.dy - 5)
      ..lineTo(center.dx + 6, center.dy + 3)
      ..quadraticBezierTo(
        center.dx + 4,
        center.dy + 8,
        center.dx,
        center.dy + 10,
      )
      ..quadraticBezierTo(
        center.dx - 4,
        center.dy + 8,
        center.dx - 6,
        center.dy + 3,
      )
      ..lineTo(center.dx - 7, center.dy - 5)
      ..close();
    canvas.drawPath(shield, Paint()..color = Color(appearance.accentColor));
    canvas.drawPath(
      shield,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final ink = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (badgeId.contains('seedling')) {
      canvas.drawLine(
        Offset(center.dx, center.dy + 5),
        Offset(center.dx, center.dy - 3),
        ink,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx - 2.4, center.dy - 3),
          width: 5,
          height: 3,
        ),
        ink,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx + 2.4, center.dy - 5),
          width: 5,
          height: 3,
        ),
        ink,
      );
    } else if (badgeId.contains('indoor')) {
      final house = Path()
        ..moveTo(center.dx - 4, center.dy - 1)
        ..lineTo(center.dx, center.dy - 5)
        ..lineTo(center.dx + 4, center.dy - 1)
        ..lineTo(center.dx + 3, center.dy + 4)
        ..lineTo(center.dx - 3, center.dy + 4)
        ..close();
      canvas.drawPath(house, ink);
      canvas.drawLine(
        Offset(center.dx, center.dy + 4),
        Offset(center.dx, center.dy),
        ink,
      );
    } else if (badgeId.contains('light')) {
      canvas.drawCircle(center, 2.3, ink);
      for (var index = 0; index < 8; index++) {
        final angle = index * math.pi / 4;
        canvas.drawLine(
          Offset(
            center.dx + math.cos(angle) * 4,
            center.dy + math.sin(angle) * 4,
          ),
          Offset(
            center.dx + math.cos(angle) * 6,
            center.dy + math.sin(angle) * 6,
          ),
          ink,
        );
      }
    } else if (badgeId.contains('hydro')) {
      final drop = Path()
        ..moveTo(center.dx, center.dy - 6)
        ..cubicTo(
          center.dx - 1,
          center.dy - 3,
          center.dx - 4,
          center.dy,
          center.dx - 3,
          center.dy + 2,
        )
        ..quadraticBezierTo(
          center.dx,
          center.dy + 7,
          center.dx + 3,
          center.dy + 2,
        )
        ..cubicTo(
          center.dx + 4,
          center.dy,
          center.dx + 1,
          center.dy - 3,
          center.dx,
          center.dy - 6,
        );
      canvas.drawPath(drop, ink);
    } else if (badgeId.contains('soil') || badgeId.contains('living')) {
      final soil = Path()
        ..moveTo(center.dx - 5, center.dy + 1)
        ..quadraticBezierTo(
          center.dx,
          center.dy - 4,
          center.dx + 5,
          center.dy + 1,
        );
      canvas.drawPath(soil, ink);
      for (final offset in const [-3.0, 0.0, 3.0]) {
        canvas.drawLine(
          Offset(center.dx + offset, center.dy + 1),
          Offset(center.dx + offset * .65, center.dy + 5),
          ink,
        );
      }
    } else {
      canvas.drawLine(
        Offset(center.dx - 3, center.dy),
        Offset(center.dx - 1, center.dy + 3),
        ink,
      );
      canvas.drawLine(
        Offset(center.dx - 1, center.dy + 3),
        Offset(center.dx + 4, center.dy - 3),
        ink,
      );
    }
  }

  void _shape(Canvas canvas, Path path, Color color) {
    final fill = Paint()..color = color;
    canvas.drawPath(path, fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: .55)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, .2),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _rounded(Canvas canvas, RRect rect, Color color) {
    canvas.drawRRect(rect, Paint()..color = color);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  void _limb(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    double width,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = width + 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HumanoidPainter old) =>
      old.appearance != appearance ||
      old.action != action ||
      old.yaw != yaw ||
      old.phase != phase ||
      old.model != model;
}

class _ProjectedTriangle {
  const _ProjectedTriangle(this.a, this.b, this.c, this.depth, this.color);

  final Offset a;
  final Offset b;
  final Offset c;
  final double depth;
  final Color color;
}

class _HeadFaceBounds {
  const _HeadFaceBounds({
    required this.centerX,
    required this.centerZ,
    required this.width,
    required this.height,
    required this.eyeY,
    required this.browY,
    required this.faceZ,
  });

  final double centerX;
  final double centerZ;
  final double width;
  final double height;
  final double eyeY;
  final double browY;
  final double faceZ;
}

class _SmoothNormals {
  const _SmoothNormals(this.vertexNormals, this.triangleNormals);

  final List<GlbPosition> vertexNormals;
  final List<GlbPosition> triangleNormals;
}
