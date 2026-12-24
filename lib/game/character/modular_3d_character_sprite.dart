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

  static const _outline = Color(0xFF2C221E);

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
    final eyeX = 47.0 + facing * 5;
    final eye = Paint()..color = _outline;
    canvas.drawCircle(Offset(eyeX, 39), 1.8, eye);
    canvas.drawCircle(Offset(eyeX + 9, 39), 1.8, eye);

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
      final glasses = Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(34, 34, 13, 9),
          const Radius.circular(3),
        ),
        glasses,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(53, 34, 13, 9),
          const Radius.circular(3),
        ),
        glasses,
      );
      canvas.drawLine(const Offset(47, 38), const Offset(53, 38), glasses);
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
    final depthByPrimitive = <GlbCharacterPrimitive, double>{};
    final projectedAll = <GlbPosition>[];
    final cosine = math.cos(yaw * math.pi / 180);
    final sine = math.sin(yaw * math.pi / 180);
    const cameraDistance = 4.0;
    const focalLength = 360.0;
    const cameraTargetY = 1.0;
    for (final primitive in primitives) {
      final posed = loadedModel.posePositions(primitive, action, phase);
      final projected = <GlbPosition>[];
      final rotated = <GlbPosition>[];
      var depthTotal = 0.0;
      for (final position in posed) {
        final rotatedX = position.x * cosine + position.z * sine;
        final rotatedZ = -position.x * sine + position.z * cosine;
        final depth = (cameraDistance - rotatedZ).clamp(0.5, 20.0).toDouble();
        final screenX = 50 + rotatedX * focalLength / depth;
        final screenY =
            110 - (position.y - cameraTargetY) * focalLength / depth;
        rotated.add(GlbPosition(rotatedX, position.y, rotatedZ));
        projected.add(GlbPosition(screenX, screenY, depth));
        projectedAll.add(GlbPosition(screenX, screenY, depth));
        depthTotal += depth;
      }
      projectedByPrimitive[primitive] = projected;
      rotatedByPrimitive[primitive] = rotated;
      depthByPrimitive[primitive] = depthTotal / projected.length;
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
    final fitScale = math.min(64 / rangeX, 192 / rangeY).toDouble();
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
      const Rect.fromLTWH(17, 207, 66, 10),
      Paint()..color = const Color(0x33000000),
    );

    final drawOrder = [...primitives]
      ..sort((a, b) => depthByPrimitive[b]!.compareTo(depthByPrimitive[a]!));
    for (final primitive in drawOrder) {
      final projected = projectedByPrimitive[primitive]!;
      final rotated = rotatedByPrimitive[primitive]!;
      final points = <Offset>[
        for (final point in projected)
          Offset(point.x * fitScale + offsetX, point.y * fitScale + offsetY),
      ];
      final materialName = primitive.materialName?.toLowerCase() ?? '';
      final isInk =
          materialName.startsWith('face_ink') ||
          materialName.startsWith('ink_');
      final color = isInk
          ? _outline
          : switch (primitive.wardrobeSlot) {
              'hair' => Color(appearance.hairColor),
              'top' => Color(appearance.topColor),
              'bottom' => Color(appearance.bottomColor),
              'shoes' => Color(appearance.shoeColor),
              'accessory' ||
              'chestBadge' ||
              'shirtPrint' => Color(appearance.accentColor),
              _ => Color(appearance.skinTone),
            };
      final litColor = isInk ? color : Color.lerp(color, Colors.white, 0.12)!;
      final shadeColor = isInk ? color : Color.lerp(color, Colors.black, 0.22)!;
      final indices = primitive.indices;
      double triangleDepth(int start) =>
          projected[indices[start]].z +
          projected[indices[start + 1]].z +
          projected[indices[start + 2]].z;
      // Far triangles first, so hidden faces cannot overwrite visible shades.
      final triangles = <int>[
        for (var start = 0; start + 2 < indices.length; start += 3) start,
      ]..sort((a, b) => triangleDepth(b).compareTo(triangleDepth(a)));
      // Unshared vertices keep each face flat: one of exactly two tones.
      final facePoints = <Offset>[];
      final faceColors = <Color>[];
      for (final start in triangles) {
        final a = indices[start];
        final b = indices[start + 1];
        final c = indices[start + 2];
        final faceColor = isCelLit(rotated[a], rotated[b], rotated[c])
            ? litColor
            : shadeColor;
        facePoints.addAll([points[a], points[b], points[c]]);
        faceColors.addAll([faceColor, faceColor, faceColor]);
      }
      final vertices = ui.Vertices(
        ui.VertexMode.triangles,
        facePoints,
        colors: faceColors,
      );
      canvas.drawVertices(vertices, ui.BlendMode.srcOver, Paint());
      final outline = Path();
      for (
        var index = 0;
        index + 1 < primitive.outlineIndices.length;
        index += 2
      ) {
        final a = points[primitive.outlineIndices[index]];
        final b = points[primitive.outlineIndices[index + 1]];
        outline
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy);
      }
      canvas.drawPath(
        outline,
        Paint()
          ..color = _outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.35 * fitScale).clamp(0.65, 1.8).toDouble()
          ..strokeJoin = StrokeJoin.round,
      );
    }
    _paintSelectedBadge(canvas);
    canvas.restore();
    return true;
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
