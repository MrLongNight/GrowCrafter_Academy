import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Modular runtime rendering of the approved C01 MVP character.
///
/// The 81 approved C01 frames remain separate transparent WebP assets. This
/// widget assembles the three-quarter standing pose from those parts so the
/// same character art is used by onboarding and the tap-to-walk world.
class C01CharacterSprite extends StatelessWidget {
  const C01CharacterSprite({this.walkPhase = 0, super.key});

  /// Normalized animation phase supplied by the tap-to-walk controller.
  final double walkPhase;

  /// Save-game identity used by the one-character MVP.
  static const String characterId = 'mvp_grower';

  /// Approved source identity in the asset pipeline.
  static const String assetCharacterId = 'C01_character-male';

  static const String _root =
      'game_assets/runtime/sprites/characters/C01_character-male/';

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      if (!width.isFinite ||
          !height.isFinite ||
          width <= 0 ||
          height <= 0) {
        return const SizedBox.shrink();
      }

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
          _root + filename,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          alignment: Alignment.center,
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
          top: y * height,
          width: w * width,
          height: h * height,
          child: image,
        );
      }

      return Stack(
        clipBehavior: Clip.none,
        children: [
          // Lower legs and shoes sit behind the trouser and torso layers.
          part(
            'c01_character-male_body_07_trans.webp',
            x: 0.32,
            y: 0.79,
            w: 0.20,
            h: 0.18,
            angle: math.sin(walkPhase) * 0.10,
            key: 'c01-left-lower-leg',
          ),
          part(
            'c01_character-male_body_07_trans.webp',
            x: 0.49,
            y: 0.79,
            w: 0.20,
            h: 0.18,
            flipX: true,
            angle: -math.sin(walkPhase) * 0.10,
            key: 'c01-right-lower-leg',
          ),
          part(
            'c01_character-male_body_08_trans.webp',
            x: 0.24,
            y: 0.91,
            w: 0.30,
            h: 0.09,
            key: 'c01-left-shoe',
          ),
          part(
            'c01_character-male_body_08_trans.webp',
            x: 0.47,
            y: 0.91,
            w: 0.30,
            h: 0.09,
            flipX: true,
            key: 'c01-right-shoe',
          ),

          // Arms are behind the torso; the source parts share the rig scale.
          part(
            'c01_character-male_body_04_trans.webp',
            x: 0.08,
            y: 0.30,
            w: 0.30,
            h: 0.32,
            angle: -math.sin(walkPhase) * 0.12,
            key: 'c01-left-upper-arm',
          ),
          part(
            'c01_character-male_body_04_trans.webp',
            x: 0.62,
            y: 0.30,
            w: 0.30,
            h: 0.32,
            flipX: true,
            angle: math.sin(walkPhase) * 0.12,
            key: 'c01-right-upper-arm',
          ),
          part(
            'c01_character-male_body_05_trans.webp',
            x: 0.08,
            y: 0.48,
            w: 0.27,
            h: 0.28,
            angle: -math.sin(walkPhase) * 0.08,
            key: 'c01-left-forearm',
          ),
          part(
            'c01_character-male_body_05_trans.webp',
            x: 0.65,
            y: 0.48,
            w: 0.27,
            h: 0.28,
            flipX: true,
            angle: math.sin(walkPhase) * 0.08,
            key: 'c01-right-forearm',
          ),

          // Torso and trousers.
          part(
            'c01_character-male_body_01_trans.webp',
            x: 0.17,
            y: 0.25,
            w: 0.66,
            h: 0.51,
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

          // Head, neutral eyes and a closed smile from the matching 3/4 set.
          part(
            'c01_character-male_head_hands_01_trans.webp',
            x: 0.25,
            y: 0.00,
            w: 0.50,
            h: 0.36,
            key: 'c01-head',
          ),
          part(
            'c01_character-male_face_parts_3q_01_trans.webp',
            x: 0.39,
            y: 0.15,
            w: 0.23,
            h: 0.09,
            key: 'c01-eyes-neutral',
          ),
          part(
            'c01_character-male_face_parts_3q_09_trans.webp',
            x: 0.42,
            y: 0.22,
            w: 0.16,
            h: 0.07,
            key: 'c01-mouth-smile',
          ),

          // Relaxed hands finish the arm silhouette.
          part(
            'c01_character-male_head_hands_05_trans.webp',
            x: 0.10,
            y: 0.67,
            w: 0.22,
            h: 0.15,
            angle: -math.sin(walkPhase) * 0.08,
            key: 'c01-left-hand',
          ),
          part(
            'c01_character-male_head_hands_05_trans.webp',
            x: 0.68,
            y: 0.67,
            w: 0.22,
            h: 0.15,
            flipX: true,
            angle: math.sin(walkPhase) * 0.08,
            key: 'c01-right-hand',
          ),
        ],
      );
    },
  );
}
