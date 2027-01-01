// dart format off
import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:material_ui/material_ui.dart';

/// Converts a normalized movement vector to the scene's character yaw.
double yawDegreesForWalkVector(Offset direction) =>
    direction.distanceSquared == 0
        ? 0
        : math.atan2(direction.dx, direction.dy) * 180 / math.pi;

/// Interpolates a heading along the shortest angular path.
double interpolateYawDegrees({
  required double startDegrees,
  required double endDegrees,
  required double progress,
}) {
  if (!startDegrees.isFinite || !endDegrees.isFinite || !progress.isFinite) {
    return startDegrees.isFinite ? startDegrees : 0;
  }
  final delta = ((endDegrees - startDegrees + 540) % 360) - 180;
  return startDegrees + delta * progress.clamp(0.0, 1.0).toDouble();
}

/// Selects the visible character action for the current movement state.
String characterAnimationActionFor({
  required bool walking,
  required String idleAction,
}) => walking ? 'walk' : idleAction;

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
    this.interaction,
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

  /// Stable gameplay metadata emitted after the player reaches this target.
  final GameplayInteraction? interaction;
}

/// Animated tap-to-walk character and deferred scene-interaction layer.
class WalkerCharacter extends ConsumerStatefulWidget {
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
    this.appearance,
    this.controlMode,
    this.foreground,
    this.foregroundBuilder,
    this.characterLabel,
    this.onFootstep,
    this.onInteraction,
    this.onInteractionBlocked,
    this.editorModeActive = false,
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

  /// Modular character wardrobe selection.
  final CharacterAppearanceProfile? appearance;

  /// Input mode; defaults to the established hybrid tap interaction.
  final PlayerControlMode? controlMode;

  /// Optional L3 scene foreground painted above the player sprite.
  final Widget? foreground;

  /// Builds a foreground with the current normalized player-foot Y position.
  final Widget Function(double playerY)? foregroundBuilder;

  /// Accessible semantics label for the player character.
  final String? characterLabel;

  /// Called at discrete intervals while the character is walking.
  final VoidCallback? onFootstep;

  /// Validates and dispatches a hotspot interaction after arrival.
  /// Return false to block its action callback.
  final bool Function(GameplayInteraction interaction)? onInteraction;

  /// Reports a hotspot interaction rejected by [onInteraction].
  final ValueChanged<GameplayInteraction>? onInteractionBlocked;

  /// When `true`, suppresses floor walking gestures and game hotspots so the
  /// Scene Asset Editor can receive direct taps, drags and two-finger pinches.
  final bool editorModeActive;

  /// Duration for a walk over the full normalized stage diagonal.
  final Duration walkDuration;

  @override
  ConsumerState<WalkerCharacter> createState() => _WalkerCharacterState();
}

class _WalkerCharacterState extends ConsumerState<WalkerCharacter>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  // Plays the arrival action (inspect, wave, ...) once after a walk.
  late final AnimationController _actionController;
  late Offset _position;
  late Offset _walkStart;
  late Offset _walkEnd;
  VoidCallback? _pendingAction;
  GameplayInteraction? _pendingInteraction;
  Widget? _speechBubble;
  int _walkStepCount = 1;
  int _lastFootstepIndex = -1;
  String _currentAction = 'idle';
  double _yawDegrees = 0;
  double _walkStartYawDegrees = 0;
  double _targetYawDegrees = 0;
  PlayerControlMode _activeControlMode = PlayerControlMode.hybridTap;
  Offset? _joystickCenter;
  Offset _joystickDelta = Offset.zero;
  WalkerHotspot? _nearbyHotspot;
  bool _showTargetIndicator = false;
  bool _walkCompletionHandled = true;

  @override
  void initState() {
    super.initState();
    _position = _clampToWalkable(widget.initialPosition);
    _walkStart = _position;
    _walkEnd = _position;
    _controller =
        AnimationController(vsync: this, duration: widget.walkDuration)
          ..addListener(_onAnimationTick)
          ..addStatusListener(_onAnimationStatus);
    _actionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addStatusListener(_onActionStatus);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onAnimationTick)
      ..removeStatusListener(_onAnimationStatus)
      ..dispose();
    _actionController
      ..removeStatusListener(_onActionStatus)
      ..dispose();
    super.dispose();
  }

  Offset get _currentPosition {
    if (!_controller.isAnimating) return _position;
    final progress = Curves.easeInOutCubic.transform(_controller.value);
    return Offset.lerp(_walkStart, _walkEnd, progress)!;
  }

  void _onAnimationTick() {
    if (!_controller.isAnimating) return;
    final progress = Curves.easeInOutCubic.transform(_controller.value);
    _yawDegrees = interpolateYawDegrees(
      startDegrees: _walkStartYawDegrees,
      endDegrees: _targetYawDegrees,
      progress: progress,
    );
    if (widget.onFootstep == null) return;
    final stepIndex = (_controller.value * _walkStepCount)
        .floor()
        .clamp(0, _walkStepCount - 1)
        .toInt();
    if (stepIndex == _lastFootstepIndex) return;
    _lastFootstepIndex = stepIndex;
    widget.onFootstep?.call();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _completeWalk();
  }

  void _completeWalk() {
    if (!mounted || _walkCompletionHandled) return;
    _walkCompletionHandled = true;
    _finishWalk();
  }

  void _onActionStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    if (_controller.isAnimating || _currentAction == 'idle') return;
    setState(() => _currentAction = 'idle');
  }

  void _finishWalk() {
    _position = _walkEnd;
    _showTargetIndicator = false;
    if (widget.onFootstep != null && _lastFootstepIndex < _walkStepCount - 1) {
      _lastFootstepIndex = _walkStepCount - 1;
      widget.onFootstep!.call();
    }
    final action = _pendingAction;
    final interaction = _pendingInteraction;
    _pendingAction = null;
    _pendingInteraction = null;
    if (interaction != null) {
      final accepted =
          interaction.isValid &&
          (widget.onInteraction?.call(interaction) ?? true);
      if (!accepted) {
        widget.onInteractionBlocked?.call(interaction);
        setState(() {
          _speechBubble = null;
          _currentAction = 'idle';
        });
        return;
      }
      setState(() {
        _speechBubble = null;
        _currentAction = interaction.characterAnimationActionId ?? 'inspect';
      });
    } else {
      // A restrained talking-idle gives ordinary arrivals a little life.
      setState(() {
        _speechBubble = null;
        _currentAction = 'idle_talking';
      });
    }
    _actionController.forward(from: 0);
    action?.call();
  }

  void _walkTo(
    Offset destination, {
    VoidCallback? onArrive,
    Widget? speechBubble,
    GameplayInteraction? interaction,
  }) {
    final target = _clampToWalkable(destination);
    final start = _currentPosition;
    final distance = (target - start).distance;
    _controller.stop(canceled: true);
    _actionController.reset();
    _walkStart = start;
    _walkEnd = target;
    _walkStepCount = (distance * 8).round().clamp(1, 8).toInt();
    _lastFootstepIndex = -1;
    _pendingAction = onArrive;
    _pendingInteraction = interaction;
    _walkCompletionHandled = false;
    _currentAction = 'walk';
    _showTargetIndicator = distance > 0;
    final direction = target - start;
    _walkStartYawDegrees = _yawDegrees;
    _targetYawDegrees = direction.distanceSquared == 0
        ? _targetYawDegrees
        : yawDegreesForWalkVector(direction);
    _speechBubble = speechBubble;
    final fraction = (distance / math.sqrt(2)).clamp(0.12, 1.0);
    final milliseconds = (widget.walkDuration.inMilliseconds * fraction)
        .round()
        .clamp(140, widget.walkDuration.inMilliseconds)
        .toInt();
    _controller.duration = Duration(milliseconds: milliseconds);
    if (distance == 0) {
      _completeWalk();
      return;
    }
    setState(() {});
    _controller.forward(from: 0).then((_) {
      _completeWalk();
      // Keep the rendered action in sync with the completed movement even if
      // the status listener and ticker future settle in the same frame.
      if (mounted && _currentAction == 'walk') {
        setState(() => _currentAction = 'idle_talking');
        _actionController.forward(from: 0);
      }
    });
  }

  void _finishJoystick() {
    _controller.stop(canceled: true);
    _lastFootstepIndex = -1;
    WalkerHotspot? nearbyHotspot;
    var nearestDistance = 0.12;
    for (final hotspot in widget.hotspots) {
      final distance = (hotspot.destination - _position).distance;
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearbyHotspot = hotspot;
      }
    }
    setState(() {
      _joystickCenter = null;
      _joystickDelta = Offset.zero;
      _showTargetIndicator = false;
      _nearbyHotspot = nearbyHotspot;
      _currentAction = 'idle';
    });
  }

  void _onFloorTap(TapUpDetails details, double width, double height) {
    if (_activeControlMode == PlayerControlMode.clickToActionOnly) return;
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

  PlayerControlMode _readControlMode() {
    if (widget.controlMode case final mode?) return mode;
    try {
      return ref.watch(playerControlModeProvider);
    } on StateError {
      // Keep the widget usable in isolated scene previews and legacy tests.
      return PlayerControlMode.hybridTap;
    }
  }

  CharacterAppearanceProfile _readAppearance() {
    if (widget.appearance case final appearance?) return appearance;
    try {
      return ref.watch(characterAppearanceProvider);
    } on StateError {
      return const CharacterAppearanceProfile();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      _activeControlMode = _readControlMode();
      final appearance = _readAppearance();
      if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
        return widget.child;
      }
      return AnimatedBuilder(
        animation: Listenable.merge([_controller, _actionController]),
        builder: (context, _) {
          final position = _currentPosition;
          final foreground =
              widget.foregroundBuilder?.call(position.dy) ?? widget.foreground;
          final depthScale = (0.82 + position.dy.clamp(0.0, 1.0) * 0.25)
              .toDouble();
          // C01's canonical full-body sprite is 260:760 (about 0.34:1).
          // Match the reference standing height instead of squeezing the
          // complete figure into the old small placeholder dimensions.
          final characterHeight = height * 0.44 * depthScale;
          final characterWidth = characterHeight * 0.342;
          final left = position.dx * width - characterWidth / 2;
          final top = position.dy * height - characterHeight;
          return Stack(
            key: const Key('walker-character-stack'),
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: widget.child),
              if (!widget.editorModeActive)
                Positioned.fill(
                  child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _onFloorTap(details, width, height),
                  onPanStart: _activeControlMode == PlayerControlMode.floatingJoystick
                      ? (details) {
                          _walkStepCount = 4;
                          _lastFootstepIndex = -1;
                          _actionController.reset();
                          _controller.repeat(
                            period: const Duration(milliseconds: 520),
                          );
                          setState(() {
                            _joystickCenter = details.localPosition;
                            _joystickDelta = Offset.zero;
                            _nearbyHotspot = null;
                            _showTargetIndicator = false;
                            _currentAction = 'walk';
                          });
                        }
                      : null,
                  onPanUpdate: _activeControlMode == PlayerControlMode.floatingJoystick
                      ? (details) {
                          final delta = details.delta;
                          final next = _clampToWalkable(Offset(
                            _position.dx + delta.dx / width,
                            _position.dy + delta.dy / height,
                          ));
                          setState(() {
                            _position = next;
                            _walkStart = next;
                            _walkEnd = next;
                            _joystickDelta = Offset(
                              (_joystickDelta.dx + delta.dx).clamp(-28.0, 28.0),
                              (_joystickDelta.dy + delta.dy).clamp(-28.0, 28.0),
                            );
                            if (delta.distanceSquared > 0) {
                              _targetYawDegrees =
                                  yawDegreesForWalkVector(delta);
                              _yawDegrees = _targetYawDegrees;
                              _walkStartYawDegrees = _yawDegrees;
                            }
                          });
                        }
                      : null,
                  onPanEnd: _activeControlMode == PlayerControlMode.floatingJoystick
                      ? (_) => _finishJoystick()
                      : null,
                ),
              ),
              if (_showTargetIndicator)
                Positioned(
                  key: const Key('walker-target-indicator'),
                  left: _walkEnd.dx * width - 16,
                  top: _walkEnd.dy * height - 16,
                  width: 32,
                  height: 32,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x443B342D),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE1B95B),
                          width: 3,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 8,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE1B95B),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!widget.editorModeActive)
                for (final hotspot in widget.hotspots)
                  _buildHotspot(hotspot, width, height),
              Positioned(
                key: const Key('walker-character-layer'),
                left: left,
                top: top,
                width: characterWidth,
                height: characterHeight,
                child: IgnorePointer(
                  child: Semantics(
                    image: true,
                    label: widget.characterLabel,
                    child: Transform.scale(
                      scale: 1,
                      child: widget.characterSprite ?? KeyedSubtree(
                        key: const Key('c01-walker-character'),
                        child: Modular3DCharacterSprite(
                          appearance: appearance,
                          animationActionId: characterAnimationActionFor(
                            walking: _currentAction == 'walk',
                            idleAction: _currentAction,
                          ),
                          yawDegrees: _yawDegrees,
                          // The 3D renderer expects a normalized 0..1 phase.
                          animationPhase: _controller.isAnimating
                              ? _controller.value
                              : _actionController.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (foreground != null)
                Positioned.fill(
                  key: const Key('walker-foreground-layer'),
                  child: IgnorePointer(child: foreground),
                ),
              if (_joystickCenter case final center?)
                Positioned(
                  left: (center.dx - 36).clamp(0.0, math.max(0.0, width - 72)).toDouble(),
                  top: (center.dy - 36).clamp(0.0, math.max(0.0, height - 72)).toDouble(),
                  width: 72,
                  height: 72,
                  key: const Key('walker-floating-joystick'),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x553B342D),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFD8B77A), width: 2),
                      ),
                      child: Align(
                        alignment: Alignment(
                          (_joystickDelta.dx / 36).clamp(-1.0, 1.0).toDouble(),
                          (_joystickDelta.dy / 36).clamp(-1.0, 1.0).toDouble(),
                        ),
                        child: Container(
                          width: 27,
                          height: 27,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1B95B),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF2C221E), width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_nearbyHotspot case final hotspot?)
                Positioned(
                  key: const Key('walker-context-action'),
                  left: (left + characterWidth + 8)
                      .clamp(4.0, math.max(4.0, width - 148))
                      .toDouble(),
                  top: (top - 42).clamp(4.0, math.max(4.0, height - 44)).toDouble(),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _nearbyHotspot = null);
                      _walkTo(
                        hotspot.destination,
                        onArrive: hotspot.onArrive,
                        speechBubble: hotspot.speechBubble,
                        interaction: hotspot.interaction ??
                            GameplayInteractionCatalog.forHotspotId(hotspot.id),
                      );
                    },
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1B95B),
                        border: Border.all(color: const Color(0xFF2C221E), width: 2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        child: Text(
                          hotspot.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF2C221E),
                            fontWeight: FontWeight.w800,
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
              interaction:
                  hotspot.interaction ??
                  GameplayInteractionCatalog.forHotspotId(hotspot.id),
            ),
            child: SizedBox.expand(
              child: hotspot.label.isEmpty
                  ? null
                  : Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: IgnorePointer(
                          child: ExcludeSemantics(
                            child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC14201C),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xAAE1B95B),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _hotspotIcon(hotspot.id),
                                  size: 13,
                                  color: const Color(0xFFE1B95B),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    hotspot.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _hotspotIcon(String id) {
    if (id.contains('door') || id.contains('exit') || id.contains('back')) {
      return Icons.door_front_door_outlined;
    }
    if (id.contains('tent')) return Icons.eco_outlined;
    if (id.contains('tablet') || id.contains('academy')) {
      return Icons.school_outlined;
    }
    if (id.contains('balcony')) return Icons.lock_outline;
    return Icons.touch_app_outlined;
  }
}
// dart format on
