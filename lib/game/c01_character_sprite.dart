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
    this.idleAnimation = false,
    super.key,
  });

  /// Normalized animation phase supplied by the tap-to-walk controller.
  final double walkPhase;

  /// Plays a subtle breathing and weight-shift loop for character previews.
  final bool idleAnimation;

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

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (widget.idleAnimation) {
      _idleController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant C01CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.idleAnimation && !oldWidget.idleAnimation) {
      _idleController.repeat();
    } else if (!widget.idleAnimation && oldWidget.idleAnimation) {
      _idleController.stop();
      _idleController.reset();
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sprite = Image.asset(
      C01CharacterSprite.assetPath,
      key: const Key('c01-character-full-body'),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );

    if (!widget.idleAnimation) {
      return Transform.translate(
        offset: Offset(0, math.sin(widget.walkPhase) * 2.2),
        child: sprite,
      );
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
