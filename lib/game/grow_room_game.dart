import 'dart:ui' as ui;

import 'package:flame/game.dart';

import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Lightweight Flame scene for the player's grow room.
class GrowRoomGame extends FlameGame {
  /// Creates a grow-room Flame scene with the initial [plants].
  GrowRoomGame({required List<PlantState> plants})
    : _plants = List<PlantState>.unmodifiable(plants);

  List<PlantState> _plants;

  /// Current plants rendered in the grow-room scene.
  List<PlantState> get plants => _plants;

  /// Updates the rendered plant list without recreating the game instance.
  void updatePlants(List<PlantState> plants) {
    _plants = List<PlantState>.unmodifiable(plants);
  }

  @override
  ui.Color backgroundColor() => const ui.Color(0xFF101A18);

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    final width = size.x;
    final height = size.y;
    if (width <= 0 || height <= 0) return;

    final wallHeight = height * 0.72;
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, width, wallHeight),
      ui.Paint()..color = const ui.Color(0xFF1E302C),
    );
    canvas.drawRect(
      ui.Rect.fromLTWH(0, wallHeight, width, height - wallHeight),
      ui.Paint()..color = const ui.Color(0xFF26352E),
    );

    final window = ui.Rect.fromLTWH(
      width * 0.08,
      height * 0.12,
      width * 0.22,
      height * 0.34,
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(window, const ui.Radius.circular(10)),
      ui.Paint()..color = const ui.Color(0xFF789B91),
    );
    canvas.drawRect(
      ui.Rect.fromLTWH(window.center.dx - 2, window.top, 4, window.height),
      ui.Paint()..color = const ui.Color(0xFF304B43),
    );
    canvas.drawRect(
      ui.Rect.fromLTWH(window.left, window.center.dy - 2, window.width, 4),
      ui.Paint()..color = const ui.Color(0xFF304B43),
    );

    final lamp = ui.Rect.fromLTWH(
      width * 0.39,
      height * 0.10,
      width * 0.22,
      height * 0.045,
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(lamp, const ui.Radius.circular(8)),
      ui.Paint()..color = const ui.Color(0xFFFFD98A),
    );
    canvas.drawPath(
      ui.Path()
        ..moveTo(lamp.left, lamp.bottom)
        ..lineTo(width * 0.30, height * 0.65)
        ..lineTo(width * 0.70, height * 0.65)
        ..lineTo(lamp.right, lamp.bottom)
        ..close(),
      ui.Paint()
        ..color = const ui.Color(0x22FFE6A6)
        ..style = ui.PaintingStyle.fill,
    );

    for (var slot = 0; slot < 3; slot++) {
      final centerX = width * (0.25 + slot * 0.25);
      final potTop = height * 0.73;
      final potWidth = width * 0.105;
      final potHeight = height * 0.16;
      final pot = ui.Rect.fromLTWH(
        centerX - potWidth / 2,
        potTop,
        potWidth,
        potHeight,
      );
      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(pot, const ui.Radius.circular(8)),
        ui.Paint()..color = const ui.Color(0xFFB66D42),
      );
      canvas.drawOval(
        ui.Rect.fromLTWH(pot.left - 3, pot.top - 5, pot.width + 6, 12),
        ui.Paint()..color = const ui.Color(0xFF60452F),
      );

      final plant = plants.where(
        (candidate) =>
            candidate.slotIndex == slot &&
            candidate.health > 0 &&
            candidate.rootHealth > 0,
      );
      if (plant.isNotEmpty) {
        final stemTop = potTop - height * 0.22;
        final stemBottom = potTop - 2;
        canvas.drawLine(
          ui.Offset(centerX, stemBottom),
          ui.Offset(centerX, stemTop),
          ui.Paint()
            ..color = const ui.Color(0xFF7DBB75)
            ..strokeWidth = 5
            ..strokeCap = ui.StrokeCap.round,
        );
        for (var leaf = 0; leaf < 5; leaf++) {
          final side = leaf.isEven ? -1.0 : 1.0;
          final level = stemTop + (leaf ~/ 2) * height * 0.035;
          final leafRect = ui.Rect.fromCenter(
            center: ui.Offset(centerX + side * width * 0.035, level),
            width: width * 0.085,
            height: height * 0.045,
          );
          canvas.drawOval(
            leafRect,
            ui.Paint()..color = const ui.Color(0xFF6FAE69),
          );
        }
      }
    }
  }
}
