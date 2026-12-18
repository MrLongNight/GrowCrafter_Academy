import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Full-body C01 reference sprite shared by onboarding and the game world.
///
/// Character selection can play a lightweight idle loop on the complete,
/// approved sprite. The modular rig assets remain separate until a verified
/// skeletal rig and frame alignment are available.
class C01CharacterSprite extends StatefulWidget {
  const C01CharacterSprite({
    this.walkPhase = 0,
    this.walking = false,
    this.idleAnimation = false,
    this.walkFrameAssetPaths = const [],
    super.key,
  });

  /// Normalized gait phase supplied by the tap-to-walk controller.
  final double walkPhase;

  /// Enables the code-driven whole-body gait while the character is moving.
  ///
  /// This is a lightweight interim gait, not a substitute for calibrated
  /// limb animation frames. The full-body reference remains the visual source.
  final bool walking;

  /// Plays a subtle breathing and weight-shift loop for character previews.
  final bool idleAnimation;

  /// Optional F01–F06 full-body frames. Used only when all six are supplied;
  /// otherwise the approved full-body reference and interim gait stay active.
  final List<String> walkFrameAssetPaths;

  /// Stable order required by the A0 walk-cycle specification.
  static const List<String> walkFrameIds = [
    'F01',
    'F02',
    'F03',
    'F04',
    'F05',
    'F06',
  ];

  /// Save-game identity used by the one-character MVP.
  static const String characterId = 'mvp_grower';

  /// Approved source identity in the asset pipeline.
  static const String assetCharacterId = 'C01_character-male';

  static const String assetPath =
      'game_assets/runtime/sprites/characters/C01_character-male/'
      'c01_character-male_full_front.webp';

  @override
  State<C01CharacterSprite> createState() => _C01CharacterSpriteState();
}

class _C01CharacterSpriteState extends State<C01CharacterSprite>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;

  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion != reduceMotion) {
      _reduceMotion = reduceMotion;
    }
    _syncIdleController();
  }

  void _syncIdleController() {
    if (widget.idleAnimation && !_reduceMotion && TickerMode.of(context)) {
      if (!_idleController.isAnimating) _idleController.repeat();
    } else if (_idleController.isAnimating) {
      _idleController.stop();
      _idleController.reset();
    }
  }

  @override
  void didUpdateWidget(covariant C01CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.idleAnimation != oldWidget.idleAnimation) {
      _syncIdleController();
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frameIndex = !_reduceMotion && widget.walking &&
            widget.walkFrameAssetPaths.length == C01CharacterSprite.walkFrameIds.length
        ? ((widget.walkPhase / (math.pi * 2)) *
                  C01CharacterSprite.walkFrameIds.length)
              .floor() %
            C01CharacterSprite.walkFrameIds.length
        : null;
    final sprite = Image.asset(
      frameIndex == null
          ? C01CharacterSprite.assetPath
          : widget.walkFrameAssetPaths[frameIndex],
      key: frameIndex == null
          ? const Key('c01-character-full-body')
          : ValueKey<String>(
              'c01-character-walk-frame-'
              '${C01CharacterSprite.walkFrameIds[frameIndex]}',
            ),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.values.last,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );

    if (_reduceMotion) return sprite;

    if (widget.walking && frameIndex != null) return sprite;

    if (widget.walking) {
      final phase = widget.walkPhase;
      final stepBounce = (1 - math.cos(phase * 2)) * 1.15;
      return Transform.translate(
        key: const Key('c01-character-walk-animation'),
        offset: Offset(math.sin(phase) * 1.1, -stepBounce),
        child: Transform.rotate(
          angle: math.sin(phase) * 0.012,
          alignment: Alignment.bottomCenter,
          child: Transform.scale(
            scaleY: 1 - stepBounce * 0.0015,
            alignment: Alignment.bottomCenter,
            child: sprite,
          ),
        ),
      );
    }

    if (!widget.idleAnimation) {
      return sprite;
    }

    return AnimatedBuilder(
      animation: _idleController,
      child: sprite,
      builder: (context, child) {
        final phase = _idleController.value * math.pi * 2;
        return Transform.translate(
          key: const Key('c01-character-idle-animation'),
          offset: Offset(
            math.sin(phase) * 1.6,
            math.sin(phase * 2) * 2.4,
          ),
          child: Transform.rotate(
            angle: math.sin(phase) * 0.012,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(
              scaleY: 1 + math.sin(phase * 2) * 0.006,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
