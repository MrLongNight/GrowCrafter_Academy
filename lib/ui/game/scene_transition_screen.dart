import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:material_ui/material_ui.dart';

/// Non-interactive street cutaway shown while travelling to a location.
final class SceneTransitionScreen extends StatefulWidget {
  const SceneTransitionScreen({
    required this.registry,
    required this.scene,
    required this.onComplete,
    super.key,
  });

  final AssetRegistry registry;
  final SceneId scene;
  final VoidCallback onComplete;

  @override
  State<SceneTransitionScreen> createState() => _SceneTransitionScreenState();
}

class _SceneTransitionScreenState extends State<SceneTransitionScreen>
    with TickerProviderStateMixin {
  static const _walkerDuration = Duration(milliseconds: 5000);
  static const _sceneDuration = Duration(milliseconds: 7000);

  late final AnimationController _walkerController;
  late final AnimationController _sceneController;

  @override
  void initState() {
    super.initState();
    _walkerController = AnimationController(
      vsync: this,
      duration: _walkerDuration,
    )..forward();
    _sceneController =
        AnimationController(vsync: this, duration: _sceneDuration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              widget.onComplete();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _walkerController.dispose();
    _sceneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const sceneLabels = WorldSceneLabels(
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
            child: ClipRect(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _walkerController,
                  _sceneController,
                ]),
                builder: (context, _) {
                  final progress = Curves.easeInOutCubic.transform(
                    _walkerController.value,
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
                        key: const Key('scene-transition-walker-position'),
                        alignment: Alignment.lerp(
                          const Alignment(-1.15, 0.78),
                          const Alignment(1.15, 0.78),
                          progress,
                        )!,
                        child: IgnorePointer(
                          child: FractionallySizedBox(
                            heightFactor: 0.34,
                            widthFactor: 0.116,
                            child: Consumer(
                              builder: (context, ref, _) =>
                                  Modular3DCharacterSprite(
                                    key: const Key('scene-transition-walker'),
                                    appearance: ref.watch(
                                      characterAppearanceProvider,
                                    ),
                                    animationActionId: 'walk',
                                    yawDegrees: 90,
                                    animationPhase:
                                        (_walkerController.value * 4) % 1,
                                  ),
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
      ),
    );
  }
}
