import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

/// Brief non-interactive street cutaway played while travelling to a location.
final class SceneTransitionScreen extends StatefulWidget {
  const SceneTransitionScreen({
    required this.registry,
    required this.scene,
    required this.onComplete,
    super.key,
  }) : assert(
         scene.isTransitionOnly,
         'Only street cutaway scenes may be used for navigation transitions.',
       );

  final AssetRegistry registry;
  final SceneId scene;
  final VoidCallback onComplete;

  @override
  State<SceneTransitionScreen> createState() => _SceneTransitionScreenState();
}

class _SceneTransitionScreenState extends State<SceneTransitionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1250),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            widget.onComplete();
          }
        });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sceneLabels = const WorldSceneLabels(
      livingRoom: '',
      jobWarehouse: '',
      disposalStation: '',
      assetFallback: '',
      tablet: '',
      notebook: '',
      bedroomDoor: '',
      apartmentDoor: '',
      startShift: '',
      disposeSurplus: '',
    );
    return Scaffold(
      key: const Key('scene-transition-screen'),
      backgroundColor: const Color(0xFFD4DBD7),
      body: SafeArea(
        child: Center(
          child: AspectRatio(
            aspectRatio: SceneViewport.aspectRatio,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final progress = Curves.easeInOutCubic.transform(
                  _controller.value,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    WorldSceneStages(
                      registry: widget.registry,
                      scene: widget.scene,
                      hourOfDay: DateTime.now().hour,
                      labels: sceneLabels,
                    ),
                    Align(
                      alignment: Alignment.lerp(
                        const Alignment(-1.15, 0.62),
                        const Alignment(1.15, 0.62),
                        progress,
                      )!,
                      child: IgnorePointer(
                        child: FractionallySizedBox(
                          heightFactor: 0.48,
                          widthFactor: 0.164,
                          child: C01CharacterSprite(
                            key: const Key('scene-transition-walker'),
                            walking: true,
                            walkPhase: _controller.value * math.pi * 8,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: WorldSceneForeground(
                          registry: widget.registry,
                          scene: widget.scene,
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 1,
                      child: ColoredBox(color: Color(0x22000000)),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
