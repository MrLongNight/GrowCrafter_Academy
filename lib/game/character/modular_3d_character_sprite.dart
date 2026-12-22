import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';

/// Paints the modular humanoid with a projected comic-book 3D silhouette.
///
/// The painter deliberately has a deterministic vector fallback so scenes and
/// widget tests never depend on native 3D runtimes or platform views.
class Modular3DCharacterSprite extends StatelessWidget {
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
  Widget build(BuildContext context) => CustomPaint(
    painter: _HumanoidPainter(
      appearance: appearance,
      action: animationActionId,
      yaw: yawDegrees,
      phase: animationPhase,
    ),
    child: const SizedBox.expand(),
  );
}

class _HumanoidPainter extends CustomPainter {
  _HumanoidPainter({
    required this.appearance,
    required this.action,
    required this.yaw,
    required this.phase,
  });

  final CharacterAppearanceProfile appearance;
  final String action;
  final double yaw;
  final double phase;

  static const _outline = Color(0xFF2C221E);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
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
    final feminine = appearance.bodyType == CharacterBodyType.female;
    final torso = Path()
      ..moveTo(feminine ? 34 : 30, 70)
      ..quadraticBezierTo(50, 62, feminine ? 66 : 70, 70)
      ..lineTo(feminine ? 73 : 78, 133)
      ..quadraticBezierTo(50, feminine ? 143 : 145, feminine ? 27 : 22, 133)
      ..close();
    _shape(canvas, torso, Color(appearance.topColor));
    _shape(
      canvas,
      Path()
        ..moveTo(30, 130)
        ..lineTo(70, 130)
        ..lineTo(67, 191)
        ..lineTo(53, 191)
        ..lineTo(50, 151)
        ..lineTo(47, 191)
        ..lineTo(33, 191)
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
      Offset(39, 183 + stride),
      Offset(34, 207),
      Color(appearance.bottomColor),
      12,
    );
    _limb(
      canvas,
      Offset(61, 183 - stride),
      Offset(66, 207),
      Color(appearance.bottomColor),
      12,
    );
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
    final hairStyle =
        appearance.selectedItemIds[WardrobeSlot.hair] ?? 'short_hair';
    final longHair = hairStyle == 'long_hair';
    final hair = Path()
      ..moveTo(longHair ? 25 : 30, 39)
      ..quadraticBezierTo(25, 4, 50, 5)
      ..quadraticBezierTo(76, 5, longHair ? 75 : 70, 39)
      ..lineTo(longHair ? 73 : 64, longHair ? 69 : 24)
      ..quadraticBezierTo(48, 34, 35, 23)
      ..lineTo(longHair ? 27 : 30, longHair ? 66 : 39)
      ..close();
    _shape(canvas, hair, Color(appearance.hairColor));
    if (hairStyle == 'curly_hair') {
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

    final accessory = appearance.selectedItemIds[WardrobeSlot.accessory];
    if (accessory == 'cap') {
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
    } else if (accessory == 'glasses') {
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
    if (appearance.selectedItemIds[WardrobeSlot.shirtPrint] == 'leaf_print') {
      final printPaint = Paint()..color = Color(appearance.accentColor);
      canvas.drawOval(
        const Rect.fromLTWH(43, 91, 8, 15),
        printPaint,
      );
      canvas.drawLine(
        const Offset(47, 92),
        const Offset(47, 108),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.2,
      );
    }
    if (appearance.chestBadgeId != null ||
        appearance.selectedItemIds.containsKey(WardrobeSlot.chestBadge)) {
      final badge = Paint()..color = Color(appearance.accentColor);
      canvas.drawCircle(const Offset(61, 84), 5, badge);
      canvas.drawCircle(
        const Offset(61, 84),
        5,
        Paint()
          ..color = _outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.restore();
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
    final vertices = ui.Vertices(ui.VertexMode.triangles, const [
      Offset(0, 0),
      Offset(2, 0),
      Offset(0, 2),
    ]);
    canvas.drawVertices(vertices, ui.BlendMode.srcOver, Paint()..color = color);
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
      old.phase != phase;
}
