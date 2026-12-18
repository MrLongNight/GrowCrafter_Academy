import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'c01_animation.dart';

/// Modular C01 cut-out rig shared by character selection and the game world.
///
/// The renderer composes the approved runtime body parts in a single Stack.
/// Walking and preview-idle both animate those same layers; no second
/// character or animation system is introduced.
class C01CharacterSprite extends StatefulWidget {
  const C01CharacterSprite({
    this.walkPhase = 0,
    this.walking = false,
    this.idleAnimation = false,
    super.key,
  });

  /// Gait phase supplied by the world movement controller.
  final double walkPhase;

  /// True while the world movement controller is moving the character.
  final bool walking;

  /// Runs the same modular rig with a subtle idle motion in character select.
  final bool idleAnimation;

  static const String characterId = 'mvp_grower';
  static const String assetCharacterId = 'C01_character-male';
  /// Approved full-body reference retained for manifest validation and visual QA.
  static const String assetPath =
      'game_assets/runtime/sprites/characters/C01_character-male/'
      'c01_character-male_full_front.webp';
  static const String _root =
      'game_assets/runtime/sprites/characters/C01_character-male/';

  @override
  State<C01CharacterSprite> createState() => C01CharacterSpriteState();
}

class C01CharacterSpriteState extends State<C01CharacterSprite>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _idleController;
  bool _reduceMotion = false;
  late final AnimationController _actionController;
  final C01AnimationPlayer _animationPlayer = C01AnimationPlayer();
  C01Pose? _actionPose;
  Duration _lastActionElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _animationPlayer.setLocomotion(
      widget.walking ? C01Locomotion.walk : C01Locomotion.idle,
    );
    _actionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addListener(_onActionTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _animationPlayer.reducedMotion = _reduceMotion;
    if (_reduceMotion || !TickerMode.of(context)) {
      _actionController.stop();
      if (_reduceMotion) {
        _animationPlayer.advance(Duration.zero);
      } else {
        _animationPlayer.cancelAction(immediate: true);
      }
      _actionPose = null;
      _lastActionElapsed = Duration.zero;
    }
    _syncIdleController();
  }

  @override
  void didUpdateWidget(covariant C01CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.idleAnimation != oldWidget.idleAnimation ||
        widget.walking != oldWidget.walking) {
      _animationPlayer.setLocomotion(
        widget.walking ? C01Locomotion.walk : C01Locomotion.idle,
      );
      _syncIdleController();
    }
  }

  /// Whether a one-shot action is currently overriding locomotion.
  bool get isActionPlaying => _animationPlayer.isActionPlaying;
  C01ActionContext? get activeActionContext =>
      _animationPlayer.activeContext;

  /// Starts a registered one-shot action with optional scene target context.
  ///
  /// The context carries stable scene/hotspot IDs without coupling this widget
  /// to gameplay or scene implementation types.
  bool playAction(
    String actionId, {
    C01ActionContext? context,
    int? priority,
  }) {
    _animationPlayer.reducedMotion = _reduceMotion;
    if (!_animationPlayer.playAction(
      actionId,
      context: context,
      priority: priority,
    )) {
      return false;
    }
    final clip = _animationPlayer.clips[actionId]!;
    _actionController.stop();
    _actionController.duration = clip.duration + clip.blendOut;
    _lastActionElapsed = Duration.zero;
    _actionPose = C01Pose.neutral;
    _actionController.forward(from: 0);
    setState(() {});
    return true;
  }

  /// Cancels the current action and resumes the current locomotion state.
  void cancelAction({bool immediate = false}) {
    final activeId = _animationPlayer.activeActionId;
    if (activeId == null) return;
    final clip = _animationPlayer.clips[activeId]!;
    _actionController.stop();
    _animationPlayer.cancelAction(immediate: immediate);
    _lastActionElapsed = Duration.zero;
    if (!immediate && !_reduceMotion && TickerMode.of(context) &&
        clip.blendOut > Duration.zero) {
      _actionController.duration = clip.blendOut;
      _actionPose = _animationPlayer.advance(Duration.zero);
      _actionController.forward(from: 0);
    } else {
      _actionPose = null;
    }
    if (mounted) setState(() {});
  }

  void _onActionTick() {
    final elapsed = Duration(
      microseconds: (_actionController.value *
              _actionController.duration!.inMicroseconds)
          .round(),
    );
    final delta = elapsed - _lastActionElapsed;
    _lastActionElapsed = elapsed;
    _actionPose = _animationPlayer.advance(delta);
    if (!_animationPlayer.isActionPlaying && _actionController.isCompleted) {
      // Keep the blended return pose until the controller has driven it home.
      _actionPose = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncIdleController();
      return;
    }
    _actionController.stop();
    _animationPlayer.cancelAction(immediate: true);
    _actionPose = null;
    _lastActionElapsed = Duration.zero;
    if (_idleController.isAnimating) _idleController.stop();
  }

  void _syncIdleController() {
    final shouldAnimate = widget.idleAnimation &&
        !widget.walking &&
        !_reduceMotion &&
        TickerMode.of(context);
    if (shouldAnimate) {
      if (!_idleController.isAnimating) _idleController.repeat();
    } else if (_idleController.isAnimating) {
      _idleController.stop();
      _idleController.reset();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _actionController
      ..removeListener(_onActionTick)
      ..dispose();
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.idleAnimation && !widget.walking && !_reduceMotion) {
      return AnimatedBuilder(
        animation: _idleController,
        builder: (context, _) => Transform.translate(
          key: const Key('c01-character-idle-animation'),
          offset: Offset(0, -math.sin(_idleController.value * math.pi * 4) * 1.5),
          child: _buildRig(
            context,
            phase: _idleController.value * math.pi * 2,
            idle: true,
            actionPose: _actionPose,
          ),
        ),
      );
    }
    return _buildRig(
      context,
      phase: _reduceMotion || !widget.walking ? 0 : widget.walkPhase,
      idle: false,
      actionPose: _actionPose,
    );
  }

  Widget _buildRig(
    BuildContext context, {
    required double phase,
    required bool idle,
    C01Pose? actionPose,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        if (!width.isFinite ||
            !height.isFinite ||
            width <= 0 ||
            height <= 0) {
          return const SizedBox.shrink();
        }

        final gait = math.sin(phase);
        final armSwing = gait * (idle ? 0.025 : 0.12);
        final forearmSwing = gait * (idle ? 0.018 : 0.08);
        final legSwing = gait * (idle ? 0.012 : 0.10);
        final handSwing = gait * (idle ? 0.015 : 0.08);
        final pose = actionPose;
        final reach = pose?.handReach ?? 0;
        final leftArmAngle = pose?.leftArm ?? -armSwing;
        final rightArmAngle = pose?.rightArm ?? armSwing;
        final leftLegAngle = pose?.leftLeg ?? legSwing;
        final rightLegAngle = pose?.rightLeg ?? -legSwing;
        final bob = (pose?.bodyBob ?? 0) +
            (idle ? math.sin(phase * 2) * 0.002 : 0.0);

        Widget part(
          String filename, {
          required double x,
          required double y,
          required double w,
          required double h,
          bool flipX = false,
          double angle = 0,
          String? key,
        }) {
          Widget image = Image.asset(
            C01CharacterSprite._root + filename,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
            key: key == null ? null : ValueKey<String>(key),
          );
          if (flipX) {
            image = Transform.scale(scaleX: -1, child: image);
          }
          if (angle != 0) {
            image = Transform.rotate(
              angle: angle,
              alignment: Alignment.topCenter,
              child: image,
            );
          }
          return Positioned(
            left: x * width,
            top: (y + bob) * height,
            width: w * width,
            height: h * height,
            child: image,
          );
        }

        return Stack(
          key: const Key('c01-character-modular-rig'),
          clipBehavior: Clip.none,
          children: [
            // Upper legs: body_06 is the existing separate thigh cut-out.
            // Its top edge is the hip pivot; body_07 starts at the knee.
            part(
              'c01_character-male_body_06_trans.webp',
              x: 0.31,
              y: 0.68,
              w: 0.22,
              h: 0.17,
              angle: leftLegAngle * 0.55,
              key: 'c01-left-upper-leg',
            ),
            part(
              'c01_character-male_body_06_trans.webp',
              x: 0.47,
              y: 0.68,
              w: 0.22,
              h: 0.17,
              flipX: true,
              angle: rightLegAngle * 0.55,
              key: 'c01-right-upper-leg',
            ),

            // Lower legs and shoes: alternating swing around the knee/ankle line.
            part(
              'c01_character-male_body_07_trans.webp',
              x: 0.32,
              y: 0.79,
              w: 0.20,
              h: 0.18,
              angle: leftLegAngle,
              key: 'c01-left-lower-leg',
            ),
            part(
              'c01_character-male_body_07_trans.webp',
              x: 0.49,
              y: 0.79,
              w: 0.20,
              h: 0.18,
              flipX: true,
              angle: rightLegAngle,
              key: 'c01-right-lower-leg',
            ),
            part(
              'c01_character-male_body_08_trans.webp',
              x: 0.24,
              y: 0.91,
              w: 0.30,
              h: 0.09,
              angle: leftLegAngle * 0.45,
              key: 'c01-left-shoe',
            ),
            part(
              'c01_character-male_body_08_trans.webp',
              x: 0.47,
              y: 0.91,
              w: 0.30,
              h: 0.09,
              flipX: true,
              angle: rightLegAngle * 0.45,
              key: 'c01-right-shoe',
            ),

            // Arms are behind the torso and swing opposite to the legs.
            part(
              'c01_character-male_body_04_trans.webp',
              x: 0.08,
              y: 0.30,
              w: 0.30,
              h: 0.32,
              angle: leftArmAngle,
              key: 'c01-left-upper-arm',
            ),
            part(
              'c01_character-male_body_04_trans.webp',
              x: 0.62,
              y: 0.30,
              w: 0.30,
              h: 0.32,
              flipX: true,
              angle: rightArmAngle,
              key: 'c01-right-upper-arm',
            ),
            part(
              'c01_character-male_body_05_trans.webp',
              x: 0.08,
              y: 0.48,
              w: 0.27,
              h: 0.28,
              angle: leftArmAngle * 0.6 - forearmSwing,
              key: 'c01-left-forearm',
            ),
            part(
              'c01_character-male_body_05_trans.webp',
              x: 0.65,
              y: 0.48,
              w: 0.27,
              h: 0.28,
              flipX: true,
              angle: rightArmAngle * 0.6 + forearmSwing,
              key: 'c01-right-forearm',
            ),

            // Central body layers.
            part(
              'c01_character-male_body_01_trans.webp',
              x: 0.17,
              y: 0.25,
              w: 0.66,
              h: 0.51,
              angle: pose?.torsoLean ?? 0,
              key: 'c01-torso',
            ),
            part(
              'c01_character-male_body_02_trans.webp',
              x: 0.29,
              y: 0.65,
              w: 0.42,
              h: 0.25,
              key: 'c01-trousers',
            ),

            // Head and matching front-view face overlays.
            part(
              'c01_character-male_head_hands_02_trans.webp',
              x: 0.25,
              y: 0.00,
              w: 0.50,
              h: 0.36,
              angle: pose?.headTilt ?? 0,
              key: 'c01-head',
            ),
            part(
              'c01_character-male_face_parts_front_01_trans.webp',
              x: 0.39,
              y: 0.15,
              w: 0.23,
              h: 0.09,
              key: 'c01-eyes-neutral',
            ),
            part(
              'c01_character-male_face_parts_front_09_trans.webp',
              x: 0.42,
              y: 0.22,
              w: 0.16,
              h: 0.07,
              key: 'c01-mouth-smile',
            ),

            // Relaxed hand sprites close the arm silhouettes.
            part(
              'c01_character-male_head_hands_05_trans.webp',
              x: 0.10,
              y: 0.67,
              w: 0.22,
              h: 0.15,
              angle: -handSwing,
              key: 'c01-left-hand',
            ),
            part(
              'c01_character-male_head_hands_05_trans.webp',
              x: 0.68 + reach * 0.055,
              y: 0.67 - reach * 0.075,
              w: 0.22,
              h: 0.15,
              flipX: true,
              angle: handSwing,
              key: 'c01-right-hand',
            ),
          ],
        );
      },
    );
  }
}
