import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'c01_animation.dart';
import 'c01_rig_geometry.dart';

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
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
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
  C01ActionContext? get activeActionContext => _animationPlayer.activeContext;

  /// Starts a registered one-shot action with optional scene target context.
  ///
  /// The context carries stable scene/hotspot IDs without coupling this widget
  /// to gameplay or scene implementation types.
  bool playAction(String actionId, {C01ActionContext? context, int? priority}) {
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
    if (!immediate &&
        !_reduceMotion &&
        TickerMode.of(context) &&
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
      microseconds:
          (_actionController.value * _actionController.duration!.inMicroseconds)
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
    final shouldAnimate =
        widget.idleAnimation &&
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
          offset: Offset(
            0,
            -math.sin(_idleController.value * math.pi * 4) * 1.5,
          ),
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
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
        return const SizedBox.shrink();
      }
      final scale = height / 480.0;
      double rad(double d) => d * math.pi / 180.0;
      double thigh(double p) => rad(-24 * math.sin(p));
      double shin(double p) => rad(32 * math.max(0, math.cos(p)));
      double shoe(double p) => -(thigh(p) + shin(p)) * 0.85;
      double upper(double p) => rad(20 * math.sin(p));
      double forearm(double p) =>
          rad(-16 - 14 * math.max(0, -math.sin(p)));
      final pose = actionPose;
      final bob = (pose?.bodyBob ?? 0) +
          (idle ? math.sin(phase * 2) * 0.002 : 0.0);
      final ft = pose?.leftLeg ?? thigh(phase);
      final bt = pose?.rightLeg ?? thigh(phase + math.pi);
      final fs = pose == null ? shin(phase) : 0.0;
      final bs = pose == null ? shin(phase + math.pi) : 0.0;
      final fa = pose?.leftArm ?? upper(phase);
      final ba = pose?.rightArm ?? upper(phase + math.pi);
      final ff = pose == null ? forearm(phase) : 0.0;
      final bf = pose == null ? forearm(phase + math.pi) : 0.0;

      const sizes = <String, C01Size2>{
        'pelvis': C01Size2(87, 108),
        'torso': C01Size2(121, 184),
        'head': C01Size2(82, 116),
        'upper_arm': C01Size2(49, 98),
        'forearm': C01Size2(33, 100),
        'thigh': C01Size2(55, 116),
        'shin': C01Size2(46, 116),
        'shoe': C01Size2(66, 48),
        'hand': C01Size2(44, 44),
      };
      final bones = <C01RigBone>[
        C01RigBone(id: 'pelvis', spriteId: 'pelvis', zIndex: 30,
          pivot: const C01Vector2(0.5, 0.5),
          attachOnParent: const C01Vector2(0.5, 0.5),
          localOffset: C01Vector2(0, -206 - bob * 480)),
        C01RigBone(id: 'leg_back_thigh', parentId: 'pelvis',
          spriteId: 'thigh', zIndex: 12, tint: '#CFCFCF',
          pivot: const C01Vector2(0.5, 0.14),
          attachOnParent: const C01Vector2(0.60, 0.50),
          localAngleRad: bt),
        C01RigBone(id: 'leg_front_thigh', parentId: 'pelvis',
          spriteId: 'thigh', zIndex: 22,
          pivot: const C01Vector2(0.5, 0.14),
          attachOnParent: const C01Vector2(0.38, 0.50),
          localAngleRad: ft),
        C01RigBone(id: 'leg_back_shin', parentId: 'leg_back_thigh',
          spriteId: 'shin', zIndex: 11, tint: '#CFCFCF',
          pivot: const C01Vector2(0.5, 0.12),
          attachOnParent: const C01Vector2(0.5, 0.86),
          localAngleRad: bs),
        C01RigBone(id: 'leg_front_shin', parentId: 'leg_front_thigh',
          spriteId: 'shin', zIndex: 21,
          pivot: const C01Vector2(0.5, 0.12),
          attachOnParent: const C01Vector2(0.5, 0.86),
          localAngleRad: fs),
        C01RigBone(id: 'leg_back_shoe', parentId: 'leg_back_shin',
          spriteId: 'shoe', zIndex: 10, tint: '#CFCFCF',
          pivot: const C01Vector2(0.28, 0.28),
          attachOnParent: const C01Vector2(0.5, 0.88),
          localAngleRad: shoe(phase + math.pi)),
        C01RigBone(id: 'leg_front_shoe', parentId: 'leg_front_shin',
          spriteId: 'shoe', zIndex: 20,
          pivot: const C01Vector2(0.28, 0.28),
          attachOnParent: const C01Vector2(0.5, 0.88),
          localAngleRad: shoe(phase)),
        C01RigBone(id: 'torso', parentId: 'pelvis', spriteId: 'torso',
          zIndex: 40, pivot: const C01Vector2(0.5, 0.86),
          attachOnParent: const C01Vector2(0.5, 0.22),
          localAngleRad: pose?.torsoLean ?? (idle ? 0 : rad(4))),
        C01RigBone(id: 'head', parentId: 'torso', spriteId: 'head',
          zIndex: 50, pivot: const C01Vector2(0.5, 0.88),
          attachOnParent: const C01Vector2(0.5, 0.10),
          localAngleRad: pose?.headTilt ?? (idle ? 0 : rad(-3))),
        C01RigBone(id: 'arm_back_upper', parentId: 'torso',
          spriteId: 'upper_arm', zIndex: 15, tint: '#CFCFCF',
          pivot: const C01Vector2(0.5, 0.15),
          attachOnParent: const C01Vector2(0.72, 0.20),
          localAngleRad: ba),
        C01RigBone(id: 'arm_front_upper', parentId: 'torso',
          spriteId: 'upper_arm', zIndex: 60,
          pivot: const C01Vector2(0.5, 0.15),
          attachOnParent: const C01Vector2(0.26, 0.20),
          localAngleRad: fa),
        C01RigBone(id: 'arm_back_forearm', parentId: 'arm_back_upper',
          spriteId: 'forearm', zIndex: 16, tint: '#CFCFCF',
          pivot: const C01Vector2(0.5, 0.14),
          attachOnParent: const C01Vector2(0.5, 0.85),
          localAngleRad: bf),
        C01RigBone(id: 'arm_front_forearm', parentId: 'arm_front_upper',
          spriteId: 'forearm', zIndex: 61,
          pivot: const C01Vector2(0.5, 0.14),
          attachOnParent: const C01Vector2(0.5, 0.85),
          localAngleRad: ff),
        C01RigBone(id: 'arm_back_hand', parentId: 'arm_back_forearm',
          spriteId: 'hand', zIndex: 17, tint: '#CFCFCF',
          pivot: const C01Vector2(0.16, 0.10),
          attachOnParent: const C01Vector2(0.5, 0.90),
          baseRotationRad: rad(30)),
        C01RigBone(id: 'arm_front_hand', parentId: 'arm_front_forearm',
          spriteId: 'hand', zIndex: 62,
          pivot: const C01Vector2(0.14, 0.88),
          attachOnParent: const C01Vector2(0.5, 0.90),
          baseRotationRad: rad(132),
          localOffset: C01Vector2(0, -(pose?.handReach ?? 0) * 12)),
      ];
      const spriteFiles = <String, String>{
        'pelvis': 'c01_character-male_body_02_trans.webp',
        'torso': 'c01_character-male_body_01_trans.webp',
        'upper_arm': 'c01_character-male_body_04_trans.webp',
        'forearm': 'c01_character-male_body_05_trans.webp',
        'thigh': 'c01_character-male_body_06_trans.webp',
        'shin': 'c01_character-male_body_07_trans.webp',
        'shoe': 'c01_character-male_body_08_trans.webp',
        'head': 'c01_character-male_head_hands_02_trans.webp',
        'hand': 'c01_character-male_head_hands_05_trans.webp',
      };
      final transforms = const C01RigSolver().solve(
        bonesInParentOrder: bones,
        targetSizes: sizes,
      );
      final layers = <Widget>[];
      for (final transform in transforms) {
        final bone = transform.bone;
        final size = sizes[bone.spriteId]!;
        final w = size.width * scale * transform.worldScale.x;
        final h = size.height * scale * transform.worldScale.y;
        final left = width / 2 + transform.worldPosition.x * scale -
            bone.pivot.x * w;
        final top = height + transform.worldPosition.y * scale -
            bone.pivot.y * h;
        Widget image = Image.asset(
          C01CharacterSprite._root + spriteFiles[bone.spriteId]!,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) =>
              const SizedBox.shrink(),
          key: ValueKey<String>('c01-bone-\${bone.id}'),
        );
        final alignment = Alignment(
          bone.pivot.x * 2 - 1, bone.pivot.y * 2 - 1);
        if (bone.flipXInLocal) {
          image = Transform.scale(scaleX: -1,
              alignment: alignment, child: image);
        }
        if (bone.tint != null) {
          image = ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0xFFCFCFCF), BlendMode.modulate),
            child: image);
        }
        if (transform.worldAngleRad != 0) {
          image = Transform.rotate(
            angle: transform.worldAngleRad,
            alignment: alignment, child: image);
        }
        layers.add(Positioned(left: left, top: top, width: w, height: h,
          child: image));
      }
      layers
        ..add(Positioned(
          left: width * 0.39, top: height * 0.15,
          width: width * 0.23, height: height * 0.09,
          child: Image.asset(C01CharacterSprite._root +
            'c01_character-male_face_parts_front_01_trans.webp',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
              const SizedBox.shrink())))
        ..add(Positioned(
          left: width * 0.42, top: height * 0.22,
          width: width * 0.16, height: height * 0.07,
          child: Image.asset(C01CharacterSprite._root +
            'c01_character-male_face_parts_front_09_trans.webp',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
              const SizedBox.shrink())));
      return Stack(key: const Key('c01-character-modular-rig'),
        clipBehavior: Clip.none, children: layers);
    });
  }
}
