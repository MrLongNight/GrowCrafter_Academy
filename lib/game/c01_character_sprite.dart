import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Full-body C01 reference sprite shared by onboarding and the game world.
///
/// The runtime uses the approved front-facing cutout as one aligned sprite.
/// The original 81 modular rig assets remain available for a later skeletal
/// animation pass; they are not independently stretched or guessed into place.
class C01CharacterSprite extends StatelessWidget {
  const C01CharacterSprite({this.walkPhase = 0, super.key});

  /// Normalized animation phase supplied by the tap-to-walk controller.
  final double walkPhase;

  /// Save-game identity used by the one-character MVP.
  static const String characterId = 'mvp_grower';

  /// Approved source identity in the asset pipeline.
  static const String assetCharacterId = 'C01_character-male';

  static const String assetPath =
      'game_assets/runtime/sprites/characters/C01_character-male/'
      'c01_character-male_full_front.webp';

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, math.sin(walkPhase) * 2.2),
    child: Image.asset(
      assetPath,
      key: const Key('c01-character-full-body'),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    ),
  );
}
