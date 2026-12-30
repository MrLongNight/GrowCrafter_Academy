import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/flutter_scene_character_view.dart';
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
    'wait' || 'waiting' || 'idle_talking' => const ['idle_talking', 'idle'],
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
    'jump' =>
      normalizedPhase < 0.22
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

/// Keeps the contact shadow proportional to the projected character width.
@visibleForTesting
double characterGroundShadowWidth(double projectedWidth) =>
    (projectedWidth * 0.72).clamp(48.0, 72.0).toDouble();

/// Keeps the outer ink contour readable at small and large render scales.
@visibleForTesting
double characterOutlineHalfWidth(double fitScale) =>
    (0.86 * fitScale).clamp(0.62, 1.04).toDouble();

/// Whether the 2D comic face overlay is visible for [yawDegrees].
@visibleForTesting
bool isComicFaceVisible(double yawDegrees) =>
    math.cos(yawDegrees * math.pi / 180) > -0.15;

/// Comic facial expression selected for a character animation action.
enum ComicFaceExpression {
  /// Relaxed friendly Ligne-Claire smile.
  friendly,

  /// Focused or gently skeptical expression for inspection and work tasks.
  focused,

  /// Wide-eyed surprised expression for jumps and rolls.
  surprised,

  /// Broad joyful grin for waving, celebrating, dancing, and talking.
  grin,
}

/// Resolves the active [ComicFaceExpression] for [action].
@visibleForTesting
ComicFaceExpression comicExpressionForAction(String action) => switch (action) {
  'wave' ||
  'celebrate' ||
  'dance' ||
  'idle_talking' ||
  'sit_talking' => ComicFaceExpression.grin,
  'jump_start' ||
  'jump_loop' ||
  'jump_land' ||
  'roll' => ComicFaceExpression.surprised,
  'inspect' ||
  'interact' ||
  'crouch_idle' ||
  'crouch_walk' ||
  'fixing_kneeling' ||
  'harvest' ||
  'water_plant' ||
  'pickup_table' ||
  'push' => ComicFaceExpression.focused,
  _ => ComicFaceExpression.friendly,
};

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
  static ui.Image? _cachedInkAtlas;
  static Future<ui.Image?>? _inkAtlasFuture;

  late final Future<GlbCharacterModel?> _modelFuture;
  ui.Image? _inkAtlas;

  @override
  void initState() {
    super.initState();
    _modelFuture = _loadModel();
    _inkAtlas = _cachedInkAtlas;
    if (_inkAtlas == null) {
      unawaited(_ensureInkAtlas());
    }
  }

  Future<void> _ensureInkAtlas() async {
    final image = await (_inkAtlasFuture ??= _buildComicInkAtlas());
    if (mounted && image != null && _inkAtlas == null) {
      setState(() => _inkAtlas = image);
    }
  }

  static Future<ui.Image?> _buildComicInkAtlas() async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 1280, 512));
      _paintComicInkAtlas(canvas);
      final picture = recorder.endRecording();
      final image = await picture.toImage(1280, 512);
      picture.dispose();
      _cachedInkAtlas = image;
      return image;
    } on Object {
      return null;
    }
  }

  Future<GlbCharacterModel?> _loadModel() async {
    try {
      return await GlbCharacterModel.load();
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => FlutterSceneCharacterView(
    animationActionId: widget.animationActionId,
    yawDegrees: widget.yawDegrees,
    fallback: FutureBuilder<GlbCharacterModel?>(
      future: _modelFuture,
      builder: (context, snapshot) => CustomPaint(
        painter: _HumanoidPainter(
          appearance: widget.appearance,
          action: widget.animationActionId,
          yaw: widget.yawDegrees,
          phase: widget.animationPhase,
          model: snapshot.data,
          inkAtlas: _inkAtlas,
        ),
        child: const SizedBox.expand(),
      ),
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
    required this.inkAtlas,
  });

  final CharacterAppearanceProfile appearance;
  final String action;
  final double yaw;
  final double phase;
  final GlbCharacterModel? model;
  final ui.Image? inkAtlas;

  static const _outline = Color(0xFF2B211D);
  static const _seamInk = Color(0xFF3D2F29);
  static final Float64List _identityMatrix = Float64List.fromList(
    const <double>[1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1],
  );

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
    if (materialName.startsWith('hair_under_')) {
      return Color(appearance.hairColor);
    }
    if (materialName == 'wardrobe_hat_beanie' ||
        materialName == 'wardrobe_hat_cap') {
      return Color(appearance.accentColor);
    }
    if (materialName == 'trim_hat_beanie') {
      return Color.lerp(Color(appearance.accentColor), _outline, 0.14)!;
    }
    if (materialName == 'trim_hat_cap') {
      return Color.lerp(
        Color(appearance.accentColor),
        const Color(0xFFF7F3EA),
        0.25,
      )!;
    }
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
        'accessory' => Color.lerp(
          Color(appearance.accentColor),
          const Color(0xFFF7F3EA),
          0.20,
        )!,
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

  (int, int) _atlasTileForPrimitive(GlbCharacterPrimitive primitive) {
    final materialName = primitive.materialName?.toLowerCase() ?? '';
    final name = primitive.name.toLowerCase();
    if (materialName.startsWith('skin') ||
        materialName.startsWith('hair_under_') ||
        materialName.startsWith('ink_')) {
      return (0, 0);
    }
    if (name.contains('hat_beanie')) {
      return (1, 0);
    }
    final slot = primitive.wardrobeSlot;
    if (slot == 'top') {
      if (materialName.startsWith('trim_')) return (0, 0);
      if (name.contains('open_jacket') || name.contains('urban_lab')) {
        return (4, 1);
      }
      if (name.contains('flannel')) return (2, 0);
      if (name.contains('hoodie')) return (3, 0);
      if (name.contains('apron') ||
          name.contains('gardener') ||
          name.contains('hydro')) {
        return (2, 1);
      }
      return (3, 1);
    }
    if (slot == 'bottom') {
      return name.contains('cargo') ? (0, 1) : (4, 0);
    }
    if (slot == 'shoes') {
      return materialName.startsWith('trim_') ? (0, 0) : (1, 1);
    }
    return (0, 0);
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

    final posedByPrimitive = <GlbCharacterPrimitive, List<GlbPosition>>{};
    var hipAnchorY = 1.02;
    var hasHipAnchor = false;
    var neckAnchorY = 1.56;
    var hasNeckAnchor = false;
    for (final primitive in primitives) {
      final clipAction = resolveCharacterAnimationClip(
        action,
        loadedModel.animationNames,
        phase: phase,
      );
      final posed = loadedModel.posePositions(primitive, clipAction, phase);
      posedByPrimitive[primitive] = posed;
      final slot = primitive.wardrobeSlot;
      if (slot == 'bottom' && posed.isNotEmpty) {
        for (final p in posed) {
          if (!hasHipAnchor || p.y > hipAnchorY) {
            hipAnchorY = p.y;
            hasHipAnchor = true;
          }
        }
      } else if (primitive.name.startsWith('body_') &&
          (primitive.materialName?.toLowerCase().startsWith('skin') ?? false) &&
          posed.isNotEmpty) {
        for (final p in posed) {
          if (!hasNeckAnchor || p.y < neckAnchorY) {
            neckAnchorY = p.y;
            hasNeckAnchor = true;
          }
        }
      }
    }
    if (!hasNeckAnchor || neckAnchorY <= hipAnchorY + 0.20) {
      neckAnchorY = hipAnchorY + 0.54;
    }
    const legLengthScale = 0.80;
    const torsoLengthScale = 1.06;
    final neckShiftY = (neckAnchorY - hipAnchorY) * (torsoLengthScale - 1);

    for (final primitive in primitives) {
      final posed = posedByPrimitive[primitive]!;
      final projected = <GlbPosition>[];
      final rotated = <GlbPosition>[];
      final slot = primitive.wardrobeSlot;
      final materialName = primitive.materialName?.toLowerCase() ?? '';
      final isBodyHead = primitive.name.startsWith('body_');
      final isFaceInk = materialName.startsWith('face_ink');
      final isGlassesMesh = primitive.name.contains('glasses');
      final isHeadGroup = isBodyHead || slot == 'hair' || isGlassesMesh;
      final isLegGroup = slot == 'bottom' || slot == 'shoes';
      final shapeBody = feminine && (slot == 'top' || slot == 'bottom');
      for (final raw in posed) {
        var px = raw.x;
        var py = raw.y;
        var pz = raw.z;
        if (isHeadGroup) {
          // Cozy Western comic-cartoon head proportion (~5.2 heads tall).
          const headBoost = 1.14;
          const pivotZ = 0.04;
          px *= headBoost * 1.03;
          py = neckAnchorY + neckShiftY + (py - neckAnchorY) * headBoost;
          pz = pivotZ + (pz - pivotZ) * headBoost;
        } else if (isLegGroup) {
          // Shorten overly long Quaternius legs (~20%) to grounded cartoon ratio.
          py = hipAnchorY - (hipAnchorY - py) * legLengthScale;
        } else if (py > hipAnchorY) {
          // Slightly lengthen torso while keeping hanging forearms undistorted.
          py = hipAnchorY + (py - hipAnchorY) * torsoLengthScale;
        }
        if (shapeBody) {
          // Subtle feminine shoulder/waist taper while keeping limb joints aligned.
          if (py > hipAnchorY + 0.22 && px.abs() < 0.24) {
            px *= 0.91;
          } else if (py >= hipAnchorY - 0.04 && py <= hipAnchorY + 0.22) {
            px *= 0.88;
          }
        } else if (slot == 'top' || slot == 'bottom') {
          // Relaxed casual comic clothing drape on torso and trouser legs.
          if (px.abs() < 0.24) {
            px *= 1.04;
          }
          pz *= 1.04;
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
    final fitScale = math.min(74 / rangeX, 192 / rangeY).toDouble();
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
    final shadowWidth = characterGroundShadowWidth(rangeX * fitScale);
    canvas.drawOval(
      Rect.fromLTWH(50 - shadowWidth / 2, 202.5, shadowWidth, 9),
      Paint()..color = const Color(0x382B211D),
    );

    final headBounds = _computeHeadBounds(headSkinPoints, faceAnchorPoints);
    final allTriangles = <_ProjectedTriangle>[];
    // Clean, even medium-fine European comic ink contour weight.
    final inkHalfWidth = characterOutlineHalfWidth(fitScale);
    final seamHalfWidth = inkHalfWidth * 0.52;
    final creaseHalfWidth = inkHalfWidth * 0.30;
    const lightX = -0.42;
    const lightY = 0.56;
    const lightZ = 0.71;
    const blankUv = Offset(128, 128);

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
      final tile = _atlasTileForPrimitive(primitive);
      final hasUvs = tile != (0, 0) && primitive.uvs.length == projected.length;
      Offset atlasUv(int vertexIndex) {
        if (!hasUvs) return blankUv;
        final (u, v) = primitive.uvs[vertexIndex];
        return Offset(
          tile.$1 * 256 + u.clamp(0.01, 0.99) * 256,
          tile.$2 * 256 + v.clamp(0.01, 0.99) * 256,
        );
      }

      final isTieAsTrim = materialName == 'ink_top_open_jacket';
      final isOpenJacketTrim = materialName == 'trim_top_open_jacket';
      final isInk = materialName.startsWith('ink_') && !isTieAsTrim;
      final isSkin = materialName.startsWith('skin');
      final isBodyHead = primitive.name.startsWith('body_');
      final isHair =
          primitive.wardrobeSlot == 'hair' &&
          !materialName.startsWith('wardrobe_hat_') &&
          !materialName.startsWith('trim_hat_');
      final color = _primitiveColor(primitive);
      // Warm matte European comic cel tones (no anime specular streaks).
      final litColor = isInk
          ? color
          : Color.lerp(color, const Color(0xFFFFFAF0), 0.04)!;
      final shadeColor = isInk
          ? color
          : isSkin
          ? Color.lerp(color, const Color(0xFF8F513E), 0.11)!
          : isHair
          ? Color.lerp(color, const Color(0xFF33221A), 0.16)!
          : Color.lerp(color, const Color(0xFF3B2820), 0.14)!;
      final celThreshold = isSkin ? 0.10 : 0.22;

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
        final faceColor = dot >= celThreshold ? litColor : shadeColor;
        allTriangles.add(
          _ProjectedTriangle(
            pa,
            pb,
            pc,
            atlasUv(a),
            atlasUv(b),
            atlasUv(c),
            avgDepth,
            faceColor,
          ),
        );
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
        // Extend ends slightly so adjacent Ligne-Claire strokes meet cleanly.
        final cap = halfWidth * 0.58;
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
          ..add(
            _ProjectedTriangle(
              q0,
              q1,
              q2,
              blankUv,
              blankUv,
              blankUv,
              edgeDepth,
              inkColor,
            ),
          )
          ..add(
            _ProjectedTriangle(
              q0,
              q2,
              q3,
              blankUv,
              blankUv,
              blankUv,
              edgeDepth,
              inkColor,
            ),
          );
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
            if (normalDot < 0.08) {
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
      final faceUvs = <Offset>[];
      final faceColors = <Color>[];
      for (final tri in allTriangles) {
        facePoints
          ..add(tri.a)
          ..add(tri.b)
          ..add(tri.c);
        faceUvs
          ..add(tri.uvA)
          ..add(tri.uvB)
          ..add(tri.uvC);
        faceColors
          ..add(tri.color)
          ..add(tri.color)
          ..add(tri.color);
      }
      final atlas = inkAtlas;
      if (atlas != null) {
        canvas.drawVertices(
          ui.Vertices(
            ui.VertexMode.triangles,
            facePoints,
            textureCoordinates: faceUvs,
            colors: faceColors,
          ),
          ui.BlendMode.modulate,
          Paint()
            ..isAntiAlias = true
            ..filterQuality = FilterQuality.medium
            ..shader = ui.ImageShader(
              atlas,
              TileMode.clamp,
              TileMode.clamp,
              _identityMatrix,
              filterQuality: FilterQuality.medium,
            ),
        );
      } else {
        canvas.drawVertices(
          ui.Vertices(ui.VertexMode.triangles, facePoints, colors: faceColors),
          ui.BlendMode.srcOver,
          Paint()..isAntiAlias = true,
        );
      }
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
    final browFill = Paint()..color = Color.lerp(hairColor, _outline, 0.32)!;
    final browEdge = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = (thinStroke * 0.72).clamp(0.45, 0.90).toDouble()
      ..strokeJoin = StrokeJoin.round;
    final scleraPaint = Paint()..color = const Color(0xFFFFFDF9);
    final irisPaint = Paint()..color = const Color(0xFF3A2820);
    final pupilPaint = Paint()..color = _outline;
    final catchlightPaint = Paint()..color = const Color(0xEEFFFFFF);
    final lidPaint = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = feminine ? mediumStroke * 1.08 : mediumStroke * 0.98
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final lowerLidPaint = Paint()
      ..color = Color.lerp(skinColor, _outline, 0.62)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = thinStroke * 0.72
      ..strokeCap = StrokeCap.round;
    final creasePaint = Paint()
      ..color = Color.lerp(
        skinColor,
        const Color(0xFF7B4634),
        0.34,
      )!.withValues(alpha: 0.54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (thinStroke * 0.60).clamp(0.42, 0.78).toDouble()
      ..strokeCap = StrokeCap.round;

    final expression = comicExpressionForAction(action);
    final happyClosedEyes =
        action == 'celebrate' && math.sin(phase * math.pi * 2) > 0.25;
    final eyeCenters = <int, Offset>{};
    final mouthY = bounds.eyeY - bounds.height * 0.215;

    // Warm curved chin-cast shadow sitting on the upper neck.
    if (cosine > 0.15) {
      final neckLeft = projectToCanvas(
        bounds.centerX - bounds.width * 0.24,
        mouthY - bounds.height * 0.145,
        bounds.centerZ + 0.015,
      );
      final neckRight = projectToCanvas(
        bounds.centerX + bounds.width * 0.24,
        mouthY - bounds.height * 0.145,
        bounds.centerZ + 0.015,
      );
      final neckBot = projectToCanvas(
        bounds.centerX,
        mouthY - bounds.height * 0.225,
        bounds.centerZ + 0.010,
      );
      final neckShadow = Path()
        ..moveTo(neckLeft.dx, neckLeft.dy)
        ..quadraticBezierTo(neckBot.dx, neckBot.dy, neckRight.dx, neckRight.dy)
        ..quadraticBezierTo(
          (neckLeft.dx + neckRight.dx) * 0.5,
          (neckLeft.dy + neckRight.dy) * 0.5 + unit * 0.35,
          neckLeft.dx,
          neckLeft.dy,
        )
        ..close();
      canvas.drawPath(
        neckShadow,
        Paint()
          ..color = Color.lerp(
            skinColor,
            const Color(0xFF7A4432),
            0.34,
          )!.withValues(alpha: 0.56),
      );
    }

    // Subtle European comic inner-ear curve in 3/4 and profile views.
    for (final side in const [-1, 1]) {
      final earFacing = -side * sine;
      if (earFacing > 0.28) {
        final earTop = projectToCanvas(
          bounds.centerX + side * bounds.width * 0.49,
          bounds.eyeY - bounds.height * 0.02,
          bounds.centerZ + 0.005,
        );
        final earBot = projectToCanvas(
          bounds.centerX + side * bounds.width * 0.49,
          bounds.eyeY - bounds.height * 0.12,
          bounds.centerZ + 0.005,
        );
        final earMid = Offset(
          (earTop.dx + earBot.dx) * 0.5 - side * unit * 0.45,
          (earTop.dy + earBot.dy) * 0.5,
        );
        final earPath = Path()
          ..moveTo(earTop.dx, earTop.dy)
          ..quadraticBezierTo(earMid.dx, earMid.dy, earBot.dx, earBot.dy);
        canvas.drawPath(
          earPath,
          Paint()
            ..color = Color.lerp(skinColor, _outline, 0.65)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = thinStroke
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Optional comic stubble (warm tone + fine vertical ticks) or full beard.
    if (appearance.facialHair == CharacterFacialHair.stubble) {
      final jawLeft = projectToCanvas(
        bounds.centerX - bounds.width * 0.36,
        mouthY + bounds.height * 0.050,
        bounds.faceZ - 0.038,
      );
      final jawRight = projectToCanvas(
        bounds.centerX + bounds.width * 0.36,
        mouthY + bounds.height * 0.050,
        bounds.faceZ - 0.038,
      );
      final chin = projectToCanvas(
        bounds.centerX,
        mouthY - bounds.height * 0.158,
        bounds.faceZ - 0.010,
      );
      final chinShade = Path()
        ..moveTo(jawLeft.dx, jawLeft.dy)
        ..quadraticBezierTo(chin.dx, chin.dy, jawRight.dx, jawRight.dy)
        ..quadraticBezierTo(
          (jawLeft.dx + jawRight.dx) * 0.5,
          (jawLeft.dy + jawRight.dy) * 0.5 + unit * 1.05,
          jawLeft.dx,
          jawLeft.dy,
        )
        ..close();
      canvas.drawPath(
        chinShade,
        Paint()
          ..color = Color.lerp(
            skinColor,
            hairColor,
            0.24,
          )!.withValues(alpha: 0.44),
      );
      final tickPaint = Paint()
        ..color = Color.lerp(hairColor, _outline, 0.44)!.withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (thinStroke * 0.58).clamp(0.42, 0.78).toDouble()
        ..strokeCap = StrokeCap.round;
      final tickLen = (unit * 0.30).clamp(0.55, 1.20).toDouble();
      for (final (fx, fy, fz) in const <(double, double, double)>[
        (-0.30, 0.015, -0.030),
        (-0.26, -0.025, -0.024),
        (-0.21, -0.062, -0.018),
        (-0.15, -0.088, -0.013),
        (-0.09, -0.105, -0.010),
        (-0.03, -0.114, -0.008),
        (0.03, -0.114, -0.008),
        (0.09, -0.105, -0.010),
        (0.15, -0.088, -0.013),
        (0.21, -0.062, -0.018),
        (0.26, -0.025, -0.024),
        (0.30, 0.015, -0.030),
        (-0.19, -0.018, -0.018),
        (-0.10, -0.052, -0.010),
        (0, -0.064, -0.007),
        (0.10, -0.052, -0.010),
        (0.19, -0.018, -0.018),
        (-0.15, 0.036, -0.010),
        (-0.07, 0.042, -0.006),
        (0, 0.044, -0.005),
        (0.07, 0.042, -0.006),
        (0.15, 0.036, -0.010),
      ]) {
        final visibility = cosine + (fx >= 0 ? 1 : -1) * sine * 0.45;
        if (visibility < 0.12) continue;
        final dp = projectToCanvas(
          bounds.centerX + bounds.width * fx,
          mouthY + bounds.height * fy,
          bounds.faceZ + fz,
        );
        canvas.drawLine(
          Offset(dp.dx, dp.dy - tickLen * 0.45),
          Offset(dp.dx, dp.dy + tickLen * 0.55),
          tickPaint,
        );
      }
    } else if (appearance.facialHair == CharacterFacialHair.beard) {
      final bLeftTop = projectToCanvas(
        bounds.centerX - bounds.width * 0.37,
        bounds.eyeY - bounds.height * 0.12,
        bounds.faceZ - 0.044,
      );
      final bRightTop = projectToCanvas(
        bounds.centerX + bounds.width * 0.37,
        bounds.eyeY - bounds.height * 0.12,
        bounds.faceZ - 0.044,
      );
      final bLeftMid = projectToCanvas(
        bounds.centerX - bounds.width * 0.25,
        mouthY - bounds.height * 0.11,
        bounds.faceZ - 0.020,
      );
      final bRightMid = projectToCanvas(
        bounds.centerX + bounds.width * 0.25,
        mouthY - bounds.height * 0.11,
        bounds.faceZ - 0.020,
      );
      final bChin = projectToCanvas(
        bounds.centerX,
        mouthY - bounds.height * 0.185,
        bounds.faceZ - 0.006,
      );
      final bUpper = projectToCanvas(
        bounds.centerX,
        mouthY + bounds.height * 0.045,
        bounds.faceZ - 0.004,
      );
      final beardPath = Path()
        ..moveTo(bLeftTop.dx, bLeftTop.dy)
        ..quadraticBezierTo(bLeftMid.dx, bLeftMid.dy, bChin.dx, bChin.dy)
        ..quadraticBezierTo(
          bRightMid.dx,
          bRightMid.dy,
          bRightTop.dx,
          bRightTop.dy,
        )
        ..quadraticBezierTo(bUpper.dx, bUpper.dy, bLeftTop.dx, bLeftTop.dy)
        ..close();
      canvas
        ..drawPath(
          beardPath,
          Paint()..color = Color.lerp(hairColor, _outline, 0.12)!,
        )
        ..drawPath(
          beardPath,
          Paint()
            ..color = _outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = thinStroke
            ..strokeJoin = StrokeJoin.round,
        );
    }

    // Semi-hooded almond European/Western comic eyes & arched filled brows.
    for (final side in const [-1, 1]) {
      final visibility = cosine + side * sine * 0.42;
      if (visibility < 0.12) continue;
      final ex = bounds.centerX + side * eyeSeparation;
      final ez = bounds.faceZ - 0.022;
      final center = projectToCanvas(ex, bounds.eyeY, ez);
      eyeCenters[side] = center;
      final rx = unit * (feminine ? 0.96 : 0.94) * foreshort;
      final ry =
          unit *
          (feminine ? 0.84 : 0.76) *
          (expression == ComicFaceExpression.surprised ? 1.28 : 1);

      if (happyClosedEyes) {
        final happyArc = Path()
          ..moveTo(center.dx - rx * 0.95, center.dy + ry * 0.18)
          ..quadraticBezierTo(
            center.dx,
            center.dy - ry * 0.86,
            center.dx + rx * 0.95,
            center.dy + ry * 0.18,
          );
        canvas.drawPath(happyArc, lidPaint);
      } else {
        final isSurprised = expression == ComicFaceExpression.surprised;
        final isFocused = expression == ComicFaceExpression.focused;
        final cornerY = center.dy + ry * (isSurprised ? 0.06 : 0.14);
        final topCtrlY =
            center.dy -
            ry * (isSurprised ? 1.42 : (isFocused && side < 0 ? 0.82 : 1.22));
        final botCtrlY = center.dy + ry * (isSurprised ? 1.15 : 0.70);
        final eyePath = Path()
          ..moveTo(center.dx - rx, cornerY)
          ..quadraticBezierTo(center.dx, topCtrlY, center.dx + rx, cornerY)
          ..quadraticBezierTo(center.dx, botCtrlY, center.dx - rx, cornerY)
          ..close();

        canvas
          ..drawPath(eyePath, scleraPaint)
          ..save()
          ..clipPath(eyePath);
        final irisScale = isSurprised ? 0.38 : 0.62;
        final ir = math.min(rx, ry * 1.05) * irisScale;
        final gazeX = sine * rx * 0.18;
        final irisCenter = Offset(
          center.dx + gazeX,
          center.dy - ry * (isSurprised ? 0.02 : 0.05),
        );
        canvas
          ..drawCircle(irisCenter, ir, irisPaint)
          ..drawCircle(irisCenter, ir * 0.56, pupilPaint)
          ..drawCircle(
            Offset(irisCenter.dx - ir * 0.32, irisCenter.dy - ir * 0.32),
            (unit * 0.16).clamp(0.35, 0.68).toDouble(),
            catchlightPaint,
          )
          ..restore();

        // Bold arched upper eyelid + flatter subtle lower eyelid.
        final upperLid = Path()
          ..moveTo(center.dx - rx * 1.05, cornerY + ry * 0.03)
          ..quadraticBezierTo(
            center.dx,
            topCtrlY - ry * 0.04,
            center.dx + rx * 1.05,
            cornerY + ry * 0.03,
          );
        final lowerLid = Path()
          ..moveTo(center.dx - rx * 0.86, cornerY + ry * 0.06)
          ..quadraticBezierTo(
            center.dx,
            botCtrlY + ry * 0.03,
            center.dx + rx * 0.86,
            cornerY + ry * 0.06,
          );
        canvas
          ..drawPath(upperLid, lidPaint)
          ..drawPath(lowerLid, lowerLidPaint);

        // Signature subtle curved under-eye crease from the close-up sheet.
        final underCrease = Path()
          ..moveTo(center.dx - rx * 0.54, center.dy + ry * 1.02)
          ..quadraticBezierTo(
            center.dx,
            center.dy + ry * 1.28,
            center.dx + rx * 0.54,
            center.dy + ry * 1.00,
          );
        canvas.drawPath(underCrease, creasePaint);

        if (feminine) {
          final lashStart = Offset(
            center.dx + side * rx * 0.96,
            cornerY - ry * 0.18,
          );
          final lashEnd = Offset(
            center.dx + side * rx * 1.24,
            cornerY - ry * 0.52,
          );
          canvas.drawLine(lashStart, lashEnd, lidPaint);
        }
      }

      // Cleanly arched filled dark-brown comic eyebrows.
      final (browInOff, browMidOff, browOutOff) = switch (expression) {
        ComicFaceExpression.grin => (0.005, 0.013, 0.003),
        ComicFaceExpression.surprised => (0.012, 0.021, 0.010),
        ComicFaceExpression.focused =>
          side < 0 ? (-0.007, 0, -0.001) : (0.003, 0.013, 0.004),
        ComicFaceExpression.friendly => (0.001, 0.009, -0.002),
      };
      final browIn = projectToCanvas(
        ex - side * eyeSeparation * 0.46,
        bounds.browY + browInOff,
        ez + 0.004,
      );
      final browMid = projectToCanvas(
        ex + side * eyeSeparation * 0.05,
        bounds.browY + browMidOff,
        ez + 0.006,
      );
      final browOut = projectToCanvas(
        ex + side * eyeSeparation * 0.52,
        bounds.browY + browOutOff,
        ez,
      );
      final browThick = unit * (feminine ? 0.32 : 0.44);
      final browShape = Path()
        ..moveTo(browIn.dx, browIn.dy - browThick * 0.56)
        ..quadraticBezierTo(
          browMid.dx,
          browMid.dy - browThick * 0.72,
          browOut.dx,
          browOut.dy - browThick * 0.18,
        )
        ..quadraticBezierTo(
          browOut.dx,
          browOut.dy + browThick * 0.28,
          browMid.dx,
          browMid.dy + browThick * 0.34,
        )
        ..quadraticBezierTo(
          browIn.dx,
          browIn.dy + browThick * 0.48,
          browIn.dx,
          browIn.dy - browThick * 0.56,
        )
        ..close();
      canvas
        ..drawPath(browShape, browFill)
        ..drawPath(browShape, browEdge);
    }

    // Sculpted Ligne-Claire nose: subtle bridge + rounded U-tip + nostril wings.
    if (cosine > 0.20) {
      final nosePaint = Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = (thinStroke * 0.96).clamp(0.58, 1.15).toDouble()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final bridgePaint = Paint()
        ..color = Color.lerp(skinColor, _outline, 0.72)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = (thinStroke * 0.80).clamp(0.48, 0.96).toDouble()
        ..strokeCap = StrokeCap.round;
      final noseShade = Paint()
        ..color = Color.lerp(
          skinColor,
          const Color(0xFF8B4F3B),
          0.30,
        )!.withValues(alpha: 0.72);
      final dir = sine >= 0 ? -1 : 1;
      final tipCenter = projectToCanvas(
        bounds.centerX + sine * bounds.width * 0.022,
        bounds.eyeY - bounds.height * 0.120,
        bounds.faceZ + 0.012,
      );
      final bridgeTop = projectToCanvas(
        bounds.centerX - dir * bounds.width * 0.044,
        bounds.eyeY - bounds.height * 0.006,
        bounds.faceZ + 0.002,
      );
      final bridgeBot = projectToCanvas(
        bounds.centerX - dir * bounds.width * 0.056,
        bounds.eyeY - bounds.height * 0.098,
        bounds.faceZ + 0.010,
      );
      final tipW = unit * 0.56 * foreshort;
      final tipH = unit * 0.34;
      // Soft warm shadow tucked under the rounded nose tip.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(tipCenter.dx, tipCenter.dy + tipH * 0.62),
          width: tipW * 2.25,
          height: unit * 0.42,
        ),
        noseShade,
      );
      // Clean vertical-slanted bridge line on the shadow side.
      canvas.drawLine(bridgeTop, bridgeBot, bridgePaint);
      // Crisp rounded U-shaped nose tip.
      final uTip = Path()
        ..moveTo(tipCenter.dx - tipW, tipCenter.dy - tipH * 0.38)
        ..quadraticBezierTo(
          tipCenter.dx,
          tipCenter.dy + tipH * 1.05,
          tipCenter.dx + tipW,
          tipCenter.dy - tipH * 0.38,
        );
      canvas.drawPath(uTip, nosePaint);
      // Subtle curved nostril wings hugging each visible side of the tip.
      for (final side in const [-1, 1]) {
        if (cosine + side * sine * 0.55 < 0.24) continue;
        final wx = tipCenter.dx + side * tipW * 1.18;
        final wy = tipCenter.dy - tipH * 0.20;
        final wing = Path()
          ..moveTo(wx - side * unit * 0.06, wy - unit * 0.24)
          ..quadraticBezierTo(
            wx + side * unit * 0.18,
            wy + unit * 0.06,
            wx - side * unit * 0.14,
            wy + unit * 0.24,
          );
        canvas.drawPath(wing, bridgePaint);
      }
    }

    // Expressive Western comic mouths + corner dimples + lower-lip shadow.
    final mLeft = projectToCanvas(
      bounds.centerX - bounds.width * 0.172,
      mouthY + 0.007,
      bounds.faceZ - 0.008,
    );
    final mMid = projectToCanvas(
      bounds.centerX,
      mouthY - 0.007,
      bounds.faceZ - 0.001,
    );
    final mRight = projectToCanvas(
      bounds.centerX + bounds.width * 0.172,
      mouthY + 0.007,
      bounds.faceZ - 0.008,
    );
    final mouthStroke = Paint()
      ..color = appearance.facialHair == CharacterFacialHair.beard
          ? const Color(0xFFFFFAF6)
          : _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = mediumStroke * 0.96
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dimplePaint = Paint()
      ..color = Color.lerp(skinColor, _outline, 0.50)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = (thinStroke * 0.68).clamp(0.45, 0.85).toDouble()
      ..strokeCap = StrokeCap.round;

    switch (expression) {
      case ComicFaceExpression.grin:
        final mBot = projectToCanvas(
          bounds.centerX,
          mouthY - 0.032,
          bounds.faceZ - 0.001,
        );
        final grin = Path()
          ..moveTo(mLeft.dx, mLeft.dy)
          ..quadraticBezierTo(
            mMid.dx,
            mMid.dy + unit * 0.12,
            mRight.dx,
            mRight.dy,
          )
          ..quadraticBezierTo(mBot.dx, mBot.dy, mLeft.dx, mLeft.dy)
          ..close();
        final mouthBounds = grin.getBounds();
        canvas
          ..save()
          ..clipPath(grin)
          ..drawRect(mouthBounds, Paint()..color = const Color(0xFF5A2524))
          // Crisp white upper teeth strip along the top of the open grin.
          ..drawRect(
            Rect.fromLTWH(
              mouthBounds.left,
              mouthBounds.top,
              mouthBounds.width,
              mouthBounds.height * 0.46,
            ),
            Paint()..color = const Color(0xFFFFFCF7),
          )
          // Subtle lower teeth / tongue hint near bottom center.
          ..drawOval(
            Rect.fromCenter(
              center: Offset(mouthBounds.center.dx, mouthBounds.bottom),
              width: mouthBounds.width * 0.56,
              height: mouthBounds.height * 0.42,
            ),
            Paint()..color = const Color(0xFFC9706A),
          )
          ..restore()
          ..drawPath(
            grin,
            Paint()
              ..color = _outline
              ..style = PaintingStyle.stroke
              ..strokeWidth = thinStroke * 1.05
              ..strokeJoin = StrokeJoin.round,
          );
      case ComicFaceExpression.surprised:
        final openCenter = projectToCanvas(
          bounds.centerX,
          mouthY - 0.008,
          bounds.faceZ - 0.002,
        );
        final openRect = Rect.fromCenter(
          center: openCenter,
          width: unit * 1.38 * foreshort,
          height: unit * 1.14,
        );
        final openPath = Path()..addOval(openRect);
        canvas
          ..save()
          ..clipPath(openPath)
          ..drawRect(openRect, Paint()..color = const Color(0xFF4E1E1D))
          ..drawRect(
            Rect.fromLTWH(
              openRect.left,
              openRect.top,
              openRect.width,
              openRect.height * 0.28,
            ),
            Paint()..color = const Color(0xFFFFFCF7),
          )
          ..drawOval(
            Rect.fromCenter(
              center: Offset(
                openRect.center.dx,
                openRect.bottom - openRect.height * 0.12,
              ),
              width: openRect.width * 0.78,
              height: openRect.height * 0.54,
            ),
            Paint()..color = const Color(0xFFC66C66),
          )
          ..restore()
          ..drawOval(
            openRect,
            Paint()
              ..color = _outline
              ..style = PaintingStyle.stroke
              ..strokeWidth = thinStroke * 1.05,
          );
      case ComicFaceExpression.focused:
        final fLeft = projectToCanvas(
          bounds.centerX - bounds.width * 0.138,
          mouthY - 0.004,
          bounds.faceZ - 0.007,
        );
        final fMid = projectToCanvas(
          bounds.centerX,
          mouthY - 0.003,
          bounds.faceZ - 0.001,
        );
        final fRight = projectToCanvas(
          bounds.centerX + bounds.width * 0.148,
          mouthY + 0.007,
          bounds.faceZ - 0.007,
        );
        final smirk = Path()
          ..moveTo(fLeft.dx, fLeft.dy)
          ..quadraticBezierTo(fMid.dx, fMid.dy, fRight.dx, fRight.dy);
        canvas
          ..drawPath(smirk, mouthStroke)
          ..drawLine(
            Offset(fRight.dx + unit * 0.10, fRight.dy - unit * 0.24),
            Offset(fRight.dx + unit * 0.24, fRight.dy + unit * 0.14),
            dimplePaint,
          );
      case ComicFaceExpression.friendly:
        final smile = Path()
          ..moveTo(mLeft.dx, mLeft.dy)
          ..quadraticBezierTo(mMid.dx, mMid.dy, mRight.dx, mRight.dy);
        canvas.drawPath(smile, mouthStroke);
        if (appearance.facialHair != CharacterFacialHair.beard) {
          for (final (pt, side) in [(mLeft, -1), (mRight, 1)]) {
            canvas.drawLine(
              Offset(pt.dx + side * unit * 0.14, pt.dy - unit * 0.22),
              Offset(pt.dx + side * unit * 0.24, pt.dy + unit * 0.14),
              dimplePaint,
            );
          }
        }
    }
    // Centered curved lower-lip shadow stroke (signature detail in mouth sheet).
    if (appearance.facialHair != CharacterFacialHair.beard &&
        expression != ComicFaceExpression.surprised) {
      final lipY = expression == ComicFaceExpression.grin
          ? mouthY - 0.038
          : mouthY - 0.024;
      final lipLeft = projectToCanvas(
        bounds.centerX - bounds.width * 0.058,
        lipY,
        bounds.faceZ - 0.003,
      );
      final lipMid = projectToCanvas(
        bounds.centerX,
        lipY - 0.004,
        bounds.faceZ - 0.001,
      );
      final lipRight = projectToCanvas(
        bounds.centerX + bounds.width * 0.058,
        lipY,
        bounds.faceZ - 0.003,
      );
      final lipCurve = Path()
        ..moveTo(lipLeft.dx, lipLeft.dy)
        ..quadraticBezierTo(lipMid.dx, lipMid.dy, lipRight.dx, lipRight.dy);
      canvas.drawPath(
        lipCurve,
        Paint()
          ..color = Color.lerp(skinColor, _outline, 0.55)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = thinStroke * 0.82
          ..strokeCap = StrokeCap.round,
      );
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
      old.model != model ||
      old.inkAtlas != inkAtlas;
}

class _ProjectedTriangle {
  const _ProjectedTriangle(
    this.a,
    this.b,
    this.c,
    this.uvA,
    this.uvB,
    this.uvC,
    this.depth,
    this.color,
  );

  final Offset a;
  final Offset b;
  final Offset c;
  final Offset uvA;
  final Offset uvB;
  final Offset uvC;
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

/// Paints the 1280x512 (5x2 tiles of 256x256) European comic-cartoon ink atlas.
///
/// The background is pure white so `BlendMode.modulate` preserves exact cel
/// colors while multiplying crisp warm-ink garment details onto every outfit.
void _paintComicInkAtlas(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1280, 512),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  final boldInk = Paint()
    ..color = const Color(0xFF2B211D)
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final fineInk = Paint()
    ..color = const Color(0xFF554741)
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final softFold = Paint()
    ..color = const Color(0xFF7A6D66)
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7
    ..strokeCap = StrokeCap.round;
  final dotFill = Paint()
    ..color = const Color(0xFF2B211D)
    ..isAntiAlias = true;

  Offset tilePt(int col, int row, double u, double v) =>
      Offset(col * 256 + u * 256, row * 256 + v * 256);

  void seg(
    int col,
    int row,
    double u1,
    double v1,
    double u2,
    double v2,
    Paint p,
  ) {
    canvas.drawLine(tilePt(col, row, u1, v1), tilePt(col, row, u2, v2), p);
  }

  void box(int col, int row, double u, double v, double w, double h, Paint p) {
    canvas.drawRect(
      Rect.fromLTWH(col * 256 + u * 256, row * 256 + v * 256, w * 256, h * 256),
      p,
    );
  }

  // Tile (0, 0): Pure white (skin, hair, outline strips, plain mounts).

  // Tile (1, 0): Ribbed knit beanie crown & folded cuff.
  for (final u in const [0.10, 0.22, 0.34, 0.46, 0.58, 0.70, 0.82, 0.94]) {
    seg(1, 0, u, 0.12, u, 0.62, softFold);
    seg(1, 0, u, 0.62, u, 0.98, fineInk);
  }
  seg(1, 0, 0, 0.62, 1, 0.62, boldInk);

  // Tile (2, 0): Overshirt / Flannel (front + back + sleeves).
  seg(2, 0, 0.16, 0.05, 0.25, 0.18, boldInk);
  seg(2, 0, 0.34, 0.05, 0.25, 0.18, boldInk);
  seg(2, 0, 0.25, 0.17, 0.25, 0.94, boldInk);
  for (final v in const [0.28, 0.46, 0.64, 0.82]) {
    canvas.drawCircle(tilePt(2, 0, 0.272, v), 2.8, dotFill);
  }
  for (final pu in const [0.10, 0.29]) {
    box(2, 0, pu, 0.26, 0.11, 0.16, fineInk);
    final flap = Path()
      ..moveTo(tilePt(2, 0, pu, 0.26).dx, tilePt(2, 0, pu, 0.26).dy)
      ..lineTo(
        tilePt(2, 0, pu + 0.055, 0.32).dx,
        tilePt(2, 0, pu + 0.055, 0.32).dy,
      )
      ..lineTo(
        tilePt(2, 0, pu + 0.11, 0.26).dx,
        tilePt(2, 0, pu + 0.11, 0.26).dy,
      );
    canvas
      ..drawPath(flap, boldInk)
      ..drawCircle(tilePt(2, 0, pu + 0.055, 0.305), 2.2, dotFill);
  }
  seg(2, 0, 0.06, 0.92, 0.44, 0.92, fineInk);
  seg(2, 0, 0.11, 0.62, 0.19, 0.67, softFold);
  seg(2, 0, 0.39, 0.67, 0.31, 0.72, softFold);
  seg(2, 0, 0.56, 0.20, 0.94, 0.20, fineInk);
  seg(2, 0, 0.75, 0.20, 0.75, 0.31, softFold);
  seg(2, 0, 0.58, 0.73, 0.92, 0.73, fineInk);
  seg(2, 0, 0.72, 0.84, 0.77, 0.95, softFold);
  seg(2, 0, 0.90, 0.81, 0.90, 0.98, boldInk);

  // Tile (3, 0): Hoodie (drawstrings, kangaroo pocket, ribbed waist & cuffs).
  final hoodCollar = Path()
    ..moveTo(tilePt(3, 0, 0.16, 0.08).dx, tilePt(3, 0, 0.16, 0.08).dy)
    ..quadraticBezierTo(
      tilePt(3, 0, 0.25, 0.20).dx,
      tilePt(3, 0, 0.25, 0.20).dy,
      tilePt(3, 0, 0.34, 0.08).dx,
      tilePt(3, 0, 0.34, 0.08).dy,
    );
  canvas.drawPath(hoodCollar, boldInk);
  seg(3, 0, 0.215, 0.16, 0.210, 0.43, boldInk);
  seg(3, 0, 0.285, 0.16, 0.290, 0.43, boldInk);
  canvas
    ..drawCircle(tilePt(3, 0, 0.210, 0.44), 2.8, dotFill)
    ..drawCircle(tilePt(3, 0, 0.290, 0.44), 2.8, dotFill);
  final kangaroo = Path()
    ..moveTo(tilePt(3, 0, 0.14, 0.59).dx, tilePt(3, 0, 0.14, 0.59).dy)
    ..lineTo(tilePt(3, 0, 0.36, 0.59).dx, tilePt(3, 0, 0.36, 0.59).dy)
    ..lineTo(tilePt(3, 0, 0.40, 0.84).dx, tilePt(3, 0, 0.40, 0.84).dy)
    ..lineTo(tilePt(3, 0, 0.10, 0.84).dx, tilePt(3, 0, 0.10, 0.84).dy)
    ..close();
  canvas.drawPath(kangaroo, boldInk);
  seg(3, 0, 0.14, 0.59, 0.10, 0.76, fineInk);
  seg(3, 0, 0.36, 0.59, 0.40, 0.76, fineInk);
  seg(3, 0, 0.05, 0.87, 0.45, 0.87, boldInk);
  for (final u in const [0.10, 0.18, 0.25, 0.32, 0.40]) {
    seg(3, 0, u, 0.87, u, 0.96, softFold);
  }
  seg(3, 0, 0.58, 0.71, 0.92, 0.71, fineInk);
  seg(3, 0, 0.89, 0.81, 0.89, 0.98, boldInk);
  seg(3, 0, 0.73, 0.84, 0.76, 0.94, softFold);

  // Tile (4, 0): Clean Jeans & Casual Trousers (natural comic drape folds).
  seg(4, 0, 0.04, 0.08, 0.46, 0.08, boldInk);
  seg(4, 0, 0.25, 0.08, 0.25, 0.24, boldInk);
  seg(4, 0, 0.25, 0.24, 0.275, 0.22, fineInk);
  seg(4, 0, 0.09, 0.09, 0.16, 0.20, fineInk);
  seg(4, 0, 0.41, 0.09, 0.34, 0.20, fineInk);
  seg(4, 0, 0.10, 0.54, 0.19, 0.57, softFold);
  seg(4, 0, 0.13, 0.60, 0.18, 0.61, softFold);
  seg(4, 0, 0.31, 0.57, 0.40, 0.54, softFold);
  seg(4, 0, 0.32, 0.61, 0.37, 0.60, softFold);
  seg(4, 0, 0.05, 0.91, 0.45, 0.91, boldInk);
  seg(4, 0, 0.54, 0.08, 0.96, 0.08, boldInk);
  seg(4, 0, 0.75, 0.08, 0.75, 0.30, fineInk);
  box(4, 0, 0.58, 0.14, 0.12, 0.15, fineInk);
  box(4, 0, 0.80, 0.14, 0.12, 0.15, fineInk);
  seg(4, 0, 0.62, 0.57, 0.69, 0.59, softFold);
  seg(4, 0, 0.81, 0.59, 0.88, 0.57, softFold);
  seg(4, 0, 0.55, 0.91, 0.95, 0.91, boldInk);

  // Tile (0, 1): Cargo Pants (waistband, fly, pockets, cargo flaps, knees, cuffs).
  seg(0, 1, 0.04, 0.08, 0.46, 0.08, boldInk);
  seg(0, 1, 0.25, 0.08, 0.25, 0.24, boldInk);
  seg(0, 1, 0.25, 0.24, 0.275, 0.22, fineInk);
  seg(0, 1, 0.09, 0.09, 0.15, 0.19, fineInk);
  seg(0, 1, 0.41, 0.09, 0.35, 0.19, fineInk);
  box(0, 1, 0.06, 0.35, 0.09, 0.15, fineInk);
  seg(0, 1, 0.06, 0.39, 0.15, 0.39, boldInk);
  box(0, 1, 0.35, 0.35, 0.09, 0.15, fineInk);
  seg(0, 1, 0.35, 0.39, 0.44, 0.39, boldInk);
  seg(0, 1, 0.11, 0.56, 0.19, 0.58, softFold);
  seg(0, 1, 0.31, 0.58, 0.39, 0.56, softFold);
  seg(0, 1, 0.05, 0.91, 0.45, 0.91, boldInk);
  seg(0, 1, 0.54, 0.08, 0.96, 0.08, boldInk);
  seg(0, 1, 0.75, 0.08, 0.75, 0.30, fineInk);
  box(0, 1, 0.58, 0.14, 0.12, 0.15, fineInk);
  box(0, 1, 0.80, 0.14, 0.12, 0.15, fineInk);
  seg(0, 1, 0.62, 0.57, 0.69, 0.59, softFold);
  seg(0, 1, 0.81, 0.59, 0.88, 0.57, softFold);
  seg(0, 1, 0.55, 0.91, 0.95, 0.91, boldInk);

  // Tile (1, 1): Sneakers & Boots (eyelets, crisscross comic laces, toe cap).
  seg(1, 1, 0.35, 0.24, 0.35, 0.66, fineInk);
  seg(1, 1, 0.65, 0.24, 0.65, 0.66, fineInk);
  for (final v in const [0.30, 0.41, 0.52, 0.62]) {
    canvas
      ..drawCircle(tilePt(1, 1, 0.36, v), 2.8, dotFill)
      ..drawCircle(tilePt(1, 1, 0.64, v), 2.8, dotFill);
    seg(1, 1, 0.36, v, 0.64, v + 0.07, boldInk);
    seg(1, 1, 0.64, v, 0.36, v + 0.07, boldInk);
  }
  final toeCap = Path()
    ..moveTo(tilePt(1, 1, 0.14, 0.78).dx, tilePt(1, 1, 0.14, 0.78).dy)
    ..quadraticBezierTo(
      tilePt(1, 1, 0.50, 0.69).dx,
      tilePt(1, 1, 0.50, 0.69).dy,
      tilePt(1, 1, 0.86, 0.78).dx,
      tilePt(1, 1, 0.86, 0.78).dy,
    );
  canvas.drawPath(toeCap, boldInk);

  // Tile (2, 1): Apron / Gardener / Hydro Vest.
  seg(2, 1, 0.15, 0.05, 0.15, 0.25, boldInk);
  seg(2, 1, 0.35, 0.05, 0.35, 0.25, boldInk);
  seg(2, 1, 0.14, 0.25, 0.36, 0.25, boldInk);
  seg(2, 1, 0.06, 0.54, 0.44, 0.54, boldInk);
  box(2, 1, 0.12, 0.60, 0.26, 0.22, boldInk);
  seg(2, 1, 0.25, 0.60, 0.25, 0.82, fineInk);
  seg(2, 1, 0.56, 0.50, 0.94, 0.50, fineInk);
  seg(2, 1, 0.78, 0.81, 0.78, 0.98, boldInk);

  // Tile (3, 1): T-Shirt / Longsleeve (crewneck collar, subtle folds, hem).
  final crewNeck = Path()
    ..moveTo(tilePt(3, 1, 0.16, 0.06).dx, tilePt(3, 1, 0.16, 0.06).dy)
    ..quadraticBezierTo(
      tilePt(3, 1, 0.25, 0.15).dx,
      tilePt(3, 1, 0.25, 0.15).dy,
      tilePt(3, 1, 0.34, 0.06).dx,
      tilePt(3, 1, 0.34, 0.06).dy,
    );
  canvas.drawPath(crewNeck, boldInk);
  seg(3, 1, 0.10, 0.36, 0.18, 0.41, softFold);
  seg(3, 1, 0.39, 0.64, 0.30, 0.69, softFold);
  seg(3, 1, 0.06, 0.92, 0.44, 0.92, fineInk);
  seg(3, 1, 0.58, 0.72, 0.92, 0.72, fineInk);
  seg(3, 1, 0.88, 0.81, 0.88, 0.98, fineInk);

  // Tile (4, 1): Open Jacket / Urban Coat (clean lapels & lower welt pockets).
  seg(4, 1, 0.15, 0.08, 0.19, 0.38, boldInk);
  seg(4, 1, 0.35, 0.08, 0.31, 0.38, boldInk);
  seg(4, 1, 0.09, 0.66, 0.19, 0.69, boldInk);
  seg(4, 1, 0.41, 0.66, 0.31, 0.69, boldInk);
  seg(4, 1, 0.06, 0.91, 0.44, 0.91, fineInk);
  seg(4, 1, 0.56, 0.22, 0.94, 0.22, fineInk);
  seg(4, 1, 0.58, 0.73, 0.92, 0.73, fineInk);
  seg(4, 1, 0.90, 0.81, 0.90, 0.98, boldInk);
}
