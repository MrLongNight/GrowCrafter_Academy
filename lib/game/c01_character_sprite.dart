import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'c01_animation.dart';
import 'c01_character_rig_v3_widget.dart';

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
    this.editorMode = false,
    this.editorOffsets = const {},
    this.editorAngles = const {},
    this.editorLayers = const {},
    this.editorSelectedBone,
    this.onEditorSelect,
    this.onEditorDrag,
    super.key,
  });

  /// Gait phase supplied by the world movement controller.
  final double walkPhase;

  /// True while the world movement controller is moving the character.
  final bool walking;

  /// Runs the same modular rig with a subtle idle motion in character select.
  final bool idleAnimation;
  final bool editorMode;
  final Map<String, Offset> editorOffsets;
  final Map<String, double> editorAngles;
  final Map<String, int> editorLayers;
  final String? editorSelectedBone;
  final ValueChanged<String>? onEditorSelect;
  final void Function(String, Offset)? onEditorDrag;

  static const String characterId = 'mvp_grower';
  static const String assetCharacterId = 'C01_character-male';

  /// Approved full-body reference retained for manifest validation and visual QA.
  static const String assetPath =
      'game_assets/runtime/sprites/characters/C01_character-male/'
      'c01_character-male_full_front.webp';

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
            phase: _idleController.value * math.pi * 2,
            idle: true,
            actionPose: _actionPose,
          ),
        ),
      );
    }
    return _buildRig(
      phase: _reduceMotion || !widget.walking ? 0 : widget.walkPhase,
      idle: false,
      actionPose: _actionPose,
    );
  }

  Widget _buildRig({
    required double phase,
    required bool idle,
    C01Pose? actionPose,
  }) {
    return C01CharacterRigV3Widget(
      phase: phase,
      idle: idle,
      walking: widget.walking,
      actionPose: actionPose,
      editorMode: widget.editorMode,
      editorOffsets: widget.editorOffsets,
      editorAngles: widget.editorAngles,
      editorLayers: widget.editorLayers,
      editorSelectedBone: widget.editorSelectedBone,
      onEditorSelect: widget.onEditorSelect,
      onEditorDrag: widget.onEditorDrag,
    );
  }
}
