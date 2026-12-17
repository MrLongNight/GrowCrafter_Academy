import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/gestures.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// A world interaction target that runs its callback only after arrival.
final class WalkerHotspot {
  /// Creates an interactive world target.
  const WalkerHotspot({
    required this.id,
    required this.bounds,
    required this.destination,
    required this.label,
    required this.onArrive,
    this.speechBubble,
  });

  /// Stable identifier used by widget tests and diagnostics.
  final String id;

  /// Normalized rectangular hit area in the 16:9 stage.
  final Rect bounds;

  /// Normalized floor position where the player stops.
  final Offset destination;

  /// Accessible label for this interaction target.
  final String label;

  /// Action invoked once the player reaches [destination].
  final VoidCallback onArrive;

  /// Optional localized bubble shown while walking to the target.
  final Widget? speechBubble;
}

/// Animated tap-to-walk character and deferred scene-interaction layer.
class WalkerCharacter extends StatefulWidget {
  /// Creates a tap-to-walk scene.
  const WalkerCharacter({
    required this.child,
    this.hotspots = const [],
    this.walkablePolygon = const [
      Offset(0.03, 0.66),
      Offset(0.97, 0.66),
      Offset(1, 0.98),
      Offset(0, 0.98),
    ],
    this.initialPosition = const Offset(0.5, 0.88),
    this.characterSprite,
    this.characterLabel,
    this.walkDuration = const Duration(milliseconds: 720),
    super.key,
  });

  /// Background and static objects composed into the 16:9 scene.
  final Widget child;

  /// Interactive hit areas whose callbacks run after the walk animation.
  final List<WalkerHotspot> hotspots;

  /// Normalized polygon defining the walkable floor.
  final List<Offset> walkablePolygon;

  /// Initial normalized position of the character's feet.
  final Offset initialPosition;

  /// Optional approved player sprite from the runtime asset manifest.
  final Widget? characterSprite;

  /// Accessible semantics label for the player character.
  final String? characterLabel;

  /// Duration for a walk over the full normalized stage diagonal.
  final Duration walkDuration;

  @override
  State<WalkerCharacter> createState() => _WalkerCharacterState();
}

class _WalkerCharacterState extends State<WalkerCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Offset _position;
  late Offset _walkStart;
  late Offset _walkEnd;
  VoidCallback? _pendingAction;
  Widget? _speechBubble;
  bool _facingLeft = false;

  @override
  void initState() {
    super.initState();
    _position = _clampToWalkable(widget.initialPosition);
    _walkStart = _position;
    _walkEnd = _position;
    _controller = AnimationController(
      vsync: this,
      duration: widget.walkDuration,
    )..addStatusListener(_onAnimationStatus);
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onAnimationStatus)
      ..dispose();
    super.dispose();
  }

  Offset get _currentPosition {
    if (!_controller.isAnimating) return _position;
    final progress = Curves.easeInOutCubic.transform(_controller.value);
    return Offset.lerp(_walkStart, _walkEnd, progress)!;
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _position = _walkEnd;
    final action = _pendingAction;
    _pendingAction = null;
    setState(() => _speechBubble = null);
    action?.call();
  }

  void _walkTo(
    Offset destination, {
    VoidCallback? onArrive,
    Widget? speechBubble,
  }) {
    final target = _clampToWalkable(destination);
    final start = _currentPosition;
    final distance = (target - start).distance;
    _controller.stop(canceled: false);
    _walkStart = start;
    _walkEnd = target;
    _pendingAction = onArrive;
    _facingLeft = target.dx < start.dx;
    _speechBubble = speechBubble;
    final fraction = (distance / math.sqrt(2)).clamp(0.12, 1.0);
    final milliseconds = (widget.walkDuration.inMilliseconds * fraction)
        .round()
        .clamp(140, widget.walkDuration.inMilliseconds)
        .toInt();
    _controller.duration = Duration(milliseconds: milliseconds);
    setState(() {});
    _controller.forward(from: 0);
  }

  void _onFloorTap(TapUpDetails details, double width, double height) {
    final destination = Offset(
      (details.localPosition.dx / width).clamp(0.0, 1.0).toDouble(),
      (details.localPosition.dy / height).clamp(0.0, 1.0).toDouble(),
    );
    _walkTo(destination);
  }

  Offset _clampToWalkable(Offset point) {
    final bounded = Offset(
      point.dx.clamp(0.0, 1.0).toDouble(),
      point.dy.clamp(0.0, 1.0).toDouble(),
    );
    final polygon = widget.walkablePolygon;
    if (polygon.length < 3 || _containsPoint(polygon, bounded)) {
      return bounded;
    }
    var closest = polygon.first;
    var bestDistance = double.infinity;
    for (var index = 0; index < polygon.length; index++) {
      final candidate = _nearestPointOnSegment(
        bounded,
        polygon[index],
        polygon[(index + 1) % polygon.length],
      );
      final distance = (candidate - bounded).distanceSquared;
      if (distance < bestDistance) {
        bestDistance = distance;
        closest = candidate;
      }
    }
    return closest;
  }

  bool _containsPoint(List<Offset> polygon, Offset point) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[i];
      final b = polygon[j];
      final denominator = b.dy - a.dy;
      final safeDenominator = denominator.abs() < 0.000001
          ? 0.000001
          : denominator;
      final crosses =
          (a.dy > point.dy) != (b.dy > point.dy) &&
          point.dx < (b.dx - a.dx) * (point.dy - a.dy) / safeDenominator + a.dx;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  Offset _nearestPointOnSegment(Offset point, Offset a, Offset b) {
    final delta = b - a;
    final lengthSquared = delta.distanceSquared;
    if (lengthSquared <= 0) return a;
    final relative = point - a;
    final projection =
        (relative.dx * delta.dx + relative.dy * delta.dy) / lengthSquared;
    final t = projection.clamp(0.0, 1.0).toDouble();
    return a + delta * t;
  }

  Rect _minimumHitRect(Rect rect, double width, double height) {
    final minWidth = math.min(1.0, 48 / width).toDouble();
    final minHeight = math.min(1.0, 48 / height).toDouble();
    final hitWidth = math.max(rect.width, minWidth).toDouble();
    final hitHeight = math.max(rect.height, minHeight).toDouble();
    return Rect.fromCenter(
      center: rect.center,
      width: hitWidth,
      height: hitHeight,
    ).intersect(const Rect.fromLTWH(0, 0, 1, 1));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
        return widget.child;
      }
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final position = _currentPosition;
          final depthScale = (0.82 + position.dy.clamp(0.0, 1.0) * 0.25)
              .toDouble();
          final characterWidth = 54 * depthScale;
          final characterHeight = 94 * depthScale;
          final left = position.dx * width - characterWidth / 2;
          final top = position.dy * height - characterHeight;
          final phase = _controller.isAnimating
              ? _controller.value * math.pi * 8
              : 0.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: widget.child),
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _onFloorTap(details, width, height),
                ),
              ),
              for (final hotspot in widget.hotspots)
                _buildHotspot(hotspot, width, height),
              Positioned(
                left: left,
                top: top,
                width: characterWidth,
                height: characterHeight,
                child: IgnorePointer(
                  child: Semantics(
                    image: true,
                    label: widget.characterLabel,
                    child: Transform.scale(
                      scaleX: _facingLeft ? -1 : 1,
                      child:
                          widget.characterSprite ??
                          CustomPaint(
                            painter: _WalkerPainter(
                              phase: phase,
                              ink: ComicPalette.ink,
                              body: ComicPalette.green,
                              clothes: ComicPalette.blue,
                              skin: const Color(0xFFE7B68D),
                            ),
                          ),
                    ),
                  ),
                ),
              ),
              if (_speechBubble != null)
                Positioned(
                  left: (position.dx * width - 95)
                      .clamp(0.0, math.max(0.0, width - 190))
                      .toDouble(),
                  top: (top - 54)
                      .clamp(0.0, math.max(0.0, height - 48))
                      .toDouble(),
                  width: 190,
                  child: IgnorePointer(child: _speechBubble!),
                ),
            ],
          );
        },
      );
    },
  );

  Widget _buildHotspot(WalkerHotspot hotspot, double width, double height) {
    final normalized = _minimumHitRect(hotspot.bounds, width, height);
    return Positioned.fromRect(
      rect: Rect.fromLTWH(
        normalized.left * width,
        normalized.top * height,
        normalized.width * width,
        normalized.height * height,
      ),
      child: Semantics(
        button: true,
        label: hotspot.label,
        child: Tooltip(
          message: hotspot.label,
          child: GestureDetector(
            key: ValueKey<String>('walker-hotspot-' + hotspot.id),
            behavior: HitTestBehavior.opaque,
            onTap: () => _walkTo(
              hotspot.destination,
              onArrive: hotspot.onArrive,
              speechBubble: hotspot.speechBubble,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _WalkerPainter extends CustomPainter {
  const _WalkerPainter({
    required this.phase,
    required this.ink,
    required this.body,
    required this.clothes,
    required this.skin,
  });

  final double phase;
  final Color ink;
  final Color body;
  final Color clothes;
  final Color skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 54, size.height / 94);
    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..style = PaintingStyle.fill;

    fill.color = skin;
    canvas.drawOval(const Rect.fromLTWH(17, 3, 21, 24), fill);
    fill.color = ink;
    canvas.drawArc(
      const Rect.fromLTWH(15, 0, 25, 20),
      math.pi,
      math.pi,
      false,
      outline,
    );
    canvas.drawOval(const Rect.fromLTWH(17, 3, 21, 24), outline);

    fill.color = body;
    final torso = Path()
      ..moveTo(13, 30)
      ..quadraticBezierTo(27, 24, 41, 31)
      ..lineTo(44, 60)
      ..quadraticBezierTo(27, 66, 10, 60)
      ..close();
    canvas.drawPath(torso, fill);
    canvas.drawPath(torso, outline);

    final armSwing = math.sin(phase) * 7;
    final leftArm = Path()
      ..moveTo(13, 35)
      ..lineTo(5 - armSwing, 55)
      ..lineTo(9 - armSwing, 61);
    final rightArm = Path()
      ..moveTo(41, 35)
      ..lineTo(48 + armSwing, 54)
      ..lineTo(44 + armSwing, 61);
    canvas.drawPath(leftArm, outline);
    canvas.drawPath(rightArm, outline);

    fill.color = clothes;
    canvas.drawRect(const Rect.fromLTWH(15, 59, 24, 14), fill);
    canvas.drawRect(const Rect.fromLTWH(15, 59, 24, 14), outline);
    final legSwing = math.sin(phase) * 8;
    final leftLeg = Path()
      ..moveTo(20, 72)
      ..lineTo(17 - legSwing, 87)
      ..lineTo(12 - legSwing, 89);
    final rightLeg = Path()
      ..moveTo(34, 72)
      ..lineTo(37 + legSwing, 87)
      ..lineTo(42 + legSwing, 89);
    canvas.drawPath(leftLeg, outline);
    canvas.drawPath(rightLeg, outline);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WalkerPainter oldDelegate) =>
      phase != oldDelegate.phase ||
      ink != oldDelegate.ink ||
      body != oldDelegate.body ||
      clothes != oldDelegate.clothes ||
      skin != oldDelegate.skin;
}
