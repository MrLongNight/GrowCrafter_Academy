import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart' as scene3d;
import 'package:growcrafter_academy/core/sim/plant/plant_visual_params.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
// vector_math is transitively pinned via flutter_scene (lockfile unchanged).
// ignore: depend_on_referenced_packages
import 'package:vector_math/vector_math.dart' as vm;

/// Canonical asset path for the unified 16-bone timelapse cannabis GLB.
const String heroPlantGlbAssetPath =
    'game_assets/runtime/plants/hero_cannabis_v1.glb';

/// Transparent 3D overlay rendering 1-3 animated timelapse plants inside the
/// open grow tent directly above the existing 2D shop pots.
///
/// Automatically falls back to a deterministic lightweight 2D comic vector
/// preview under headless `flutter test` bindings or when GPU initialization
/// is unavailable.
class Plant3DTentOverlay extends StatefulWidget {
  /// Creates a 3D grow-tent plant overlay for up to 3 plant slots.
  const Plant3DTentOverlay({
    required this.plants,
    this.assetPath = heroPlantGlbAssetPath,
    this.forceFallbackForTest = false,
    super.key,
  });

  /// Continuous visual parameters for each living plant (max 3 slots).
  final List<PlantVisualParams> plants;

  /// Bundled GLB asset path.
  final String assetPath;

  /// Forces the headless-safe fallback renderer (used in widget tests).
  final bool forceFallbackForTest;

  /// Lush flowering preview snapshot so the 3D plant can be inspected in an
  /// empty tent (`0/3`) inside Dev/Inspector builds.
  static PlantVisualParams demoPreviewPlantVisuals() => PlantVisualParams(
    growthProgress: 0.78,
    budMaturity: 0.65,
    originMode: PlantOriginMode.seed,
    heightScale: 1,
    widthScale: 1,
    budScale: 1.1,
    strainTintRgb: const [1, 1, 1],
    purpleFade: 0.15,
    autumnFade: 0.05,
    circadianPhase: 0.5,
    circadianWeight: 0.45,
    windSpeed: 0.8,
    windWeight: 0.35,
    droopy: 0,
    yellowLowerLeaves: 0,
    crispyTips: 0,
    curledUp: 0,
    whiteFuzz: 0,
    potMoistureState: PotMoistureVisualState.normal,
  );

  @override
  State<Plant3DTentOverlay> createState() => _Plant3DTentOverlayState();
}

class _Plant3DTentOverlayState extends State<Plant3DTentOverlay> {
  scene3d.Scene? _scene;
  final List<_PlantSlotRig> _rigs = [];

  scene3d.Node? _templateRoot;
  bool _sceneReady = false;
  bool _useFallback = false;
  String? _fallbackReason;
  bool _disposed = false;

  bool get _isTestBinding {
    final name = WidgetsBinding.instance.runtimeType.toString();
    return name.contains('TestWidgets') || name.contains('AutomatedTest');
  }

  @override
  void initState() {
    super.initState();
    if (widget.forceFallbackForTest || _isTestBinding) {
      _useFallback = true;
      return;
    }
    unawaited(_initScene());
  }

  @override
  void didUpdateWidget(covariant Plant3DTentOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_useFallback) return;
    if (_sceneReady && _templateRoot != null) {
      _syncPlantSlots();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _clearRigs();
    _scene?.removeAll();
    super.dispose();
  }

  Future<void> _initScene() async {
    try {
      scene3d.FlutterScene.ensureInitialized();
      final scene = scene3d.Scene();
      _scene = scene;
      await scene3d.Scene.initializeStaticResources();
      if (_disposed) return;

      // Overhead grow-LED directional light + soft studio IBL bounce; keep
      // skybox null so the 2D comic tent & 2D shop pots show seamlessly behind.
      scene
        ..skybox = null
        ..environment = scene3d.EnvironmentMap.studio()
        ..environmentIntensity = 0.85
        ..directionalLight = scene3d.DirectionalLight(
          direction: vm.Vector3(-0.18, -0.92, -0.35),
          color: vm.Vector3(1, 0.98, 0.93),
          intensity: 2.6,
        );

      final template = await scene3d.Node.fromGlbAsset(widget.assetPath);
      if (_disposed) return;

      _templateRoot = template;
      _sceneReady = true;
      _syncPlantSlots();
      if (mounted) setState(() {});
    } on Object catch (error) {
      if (!_disposed && mounted) {
        setState(() {
          _fallbackReason = error.toString();
          _useFallback = true;
        });
      }
    }
  }

  void _clearRigs() {
    for (final rig in _rigs) {
      rig.dispose();
    }
    _rigs.clear();
  }

  void _syncPlantSlots() {
    final template = _templateRoot;
    final scene = _scene;
    if (template == null || scene == null) return;

    final visibleCount = math.min(3, widget.plants.length);
    if (_rigs.length != visibleCount) {
      _clearRigs();
      scene.removeAll();
      final xSlots = _slotXPositions(visibleCount);
      for (var i = 0; i < visibleCount; i++) {
        final instance = template.clone();
        final rig = _PlantSlotRig(
          root: instance,
          slotIndex: i,
          baseX: xSlots[i],
        );
        _rigs.add(rig);
        scene.add(instance);
      }
    }

    for (var i = 0; i < _rigs.length; i++) {
      _rigs[i].applyParams(widget.plants[i]);
    }
  }

  List<double> _slotXPositions(int count) => switch (count) {
    1 => const [0],
    2 => const [-0.36, 0.36],
    _ => const [-0.46, 0, 0.46],
  };

  @override
  Widget build(BuildContext context) {
    if (widget.plants.isEmpty) return const SizedBox.shrink();

    final scene = _scene;
    if (_useFallback || !_sceneReady || scene == null) {
      return IgnorePointer(
        child: Stack(
          key: const Key('plant-3d-fallback'),
          fit: StackFit.expand,
          children: [
            _HeadlessPlantFallback(
              key: const Key('tent-3d-plant-fallback'),
              plants: widget.plants,
            ),
            if (kSceneInspectorAvailable && _fallbackReason != null)
              Positioned(
                left: 4,
                right: 4,
                bottom: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xDD202020),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      _fallbackReason!,
                      key: const Key('plant-3d-fallback-reason'),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return IgnorePointer(
      child: scene3d.SceneView(
        scene,
        key: const Key('tent-3d-plant-scene'),
        camera: scene3d.PerspectiveCamera(
          fovRadiansY: 36 * math.pi / 180,
          position: vm.Vector3(0, 0.86, 2.35),
          target: vm.Vector3(0, 0.56, 0),
        ),
      ),
    );
  }
}

final class _PlantSlotRig {
  _PlantSlotRig({
    required this.root,
    required this.slotIndex,
    required this.baseX,
  }) {
    _growAnim = root.findAnimationByName('grow_cycle');
    _circadianAnim = root.findAnimationByName('circadian_breath');
    _windAnim = root.findAnimationByName('wind_sway');

    if (_growAnim != null) {
      _growClip = root.createAnimationClip(_growAnim!)
        ..loop = false
        ..playbackTimeScale = 0
        ..weight = 1
        ..play();
    }
    if (_circadianAnim != null) {
      _circadianClip = root.createAnimationClip(_circadianAnim!)
        ..loop = true
        ..playbackTimeScale = 0
        ..weight = 0.25
        ..play();
    }
    if (_windAnim != null) {
      _windClip = root.createAnimationClip(_windAnim!)
        ..loop = true
        ..playbackTimeScale = 1
        ..weight = 0.25
        ..play();
    }

    _collectMeshNodes(root);
  }

  final scene3d.Node root;
  final int slotIndex;
  final double baseX;

  scene3d.Animation? _growAnim;
  scene3d.Animation? _circadianAnim;
  scene3d.Animation? _windAnim;
  scene3d.AnimationClip? _growClip;
  scene3d.AnimationClip? _circadianClip;
  scene3d.AnimationClip? _windClip;

  final List<scene3d.Node> _morphedNodes = [];
  final List<scene3d.PhysicallyBasedMaterial> _materials = [];

  void _collectMeshNodes(scene3d.Node node) {
    if (node.morphTargetCount > 0) {
      _morphedNodes.add(node);
    }
    final mesh = node.mesh;
    if (mesh != null) {
      for (final primitive in mesh.primitives) {
        final mat = primitive.material;
        if (mat is scene3d.PhysicallyBasedMaterial &&
            !_materials.contains(mat)) {
          _materials.add(mat);
        }
      }
    }
    for (final child in node.children) {
      _collectMeshNodes(child);
    }
  }

  void applyParams(PlantVisualParams params) {
    // Ground plant base cleanly onto the 2D pot soil surface; slight yaw
    // variation per slot keeps 3-plant canopies looking organic.
    const slotYaws = [-0.42, 0.28, 0.88];
    final yaw = slotYaws[slotIndex % slotYaws.length];
    const baseScale = 0.72;
    root
      ..position = vm.Vector3(baseX, 0.16, slotIndex == 1 ? 0.04 : -0.02)
      ..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), yaw)
      ..scale = vm.Vector3(
        baseScale * params.widthScale,
        baseScale * params.heightScale,
        baseScale * params.widthScale,
      );

    // 1. Scrub timelapse growth timeline directly (0.0 -> 1.0).
    if (_growClip != null && _growAnim != null) {
      final duration = _growAnim!.endTime;
      _growClip!
        ..playbackTime = (params.growthProgress * duration)
            .clamp(0, duration)
            .toDouble()
        ..weight = 1;
    }

    // 2. Synchronize circadian day/night praying-sleeping breath to tent clock.
    if (_circadianClip != null && _circadianAnim != null) {
      final duration = _circadianAnim!.endTime;
      _circadianClip!
        ..playbackTime = (params.circadianPhase * duration)
            .clamp(0, duration)
            .toDouble()
        ..weight = (params.circadianWeight * 0.35).clamp(0, 0.5).toDouble();
    }

    // 3. Drive continuous canopy wind sway from tent air exchange.
    if (_windClip != null) {
      _windClip!
        ..playbackTimeScale = params.windSpeed
        ..weight = (params.windWeight * 0.38).clamp(0, 0.5).toDouble();
    }

    // 4. Drive morph targets: 0=droop, 1=taco_curl, 2=bud_swell.
    final budSwell = (params.budMaturity * params.budScale)
        .clamp(0, 1.2)
        .toDouble();
    for (final node in _morphedNodes) {
      if (node.morphTargetCount >= 1) {
        node.setMorphWeight(0, params.droopy);
      }
      if (node.morphTargetCount >= 2) {
        node.setMorphWeight(1, params.curledUp);
      }
      if (node.morphTargetCount >= 3) {
        node.setMorphWeight(2, budSwell);
      }
    }

    // 5. Modulate PBR baseColorFactor smoothly for strain tint & symptoms.
    final tint = computePlantTint(params);
    for (final mat in _materials) {
      mat.baseColorFactor = tint;
    }
  }

  void dispose() {
    _growClip?.stop();
    _circadianClip?.stop();
    _windClip?.stop();
  }
}

/// Computes the linear RGBA color multiplier from [PlantVisualParams] for
/// strain hue, autumn fade, anthocyanin purple, nutrient yellowing, tip burn,
/// and powdery mildew.
vm.Vector4 computePlantTint(PlantVisualParams params) {
  var r = params.strainTintRgb.isNotEmpty ? params.strainTintRgb[0] : 1.0;
  var g = params.strainTintRgb.length > 1 ? params.strainTintRgb[1] : 1.0;
  var b = params.strainTintRgb.length > 2 ? params.strainTintRgb[2] : 1.0;

  // Lower-leaf yellowing & late-flower autumn warmth.
  final yellow = math.max(
    params.yellowLowerLeaves * 0.55,
    params.autumnFade * 0.45,
  );
  r += yellow * 0.22;
  g += yellow * 0.08;
  b -= yellow * 0.28;

  // Crispy tips slightly desaturate toward warm dry tan.
  r += params.crispyTips * 0.14;
  g -= params.crispyTips * 0.10;
  b -= params.crispyTips * 0.18;

  // Anthocyanin purple fade (e.g. night_market / cool nights).
  r += params.purpleFade * 0.12;
  g -= params.purpleFade * 0.24;
  b += params.purpleFade * 0.22;

  // Powdery mildew shifts overall canopy brightness slightly pale/chalky.
  final fuzz = params.whiteFuzz * 0.45;
  r = r + (1.28 - r) * fuzz;
  g = g + (1.28 - g) * fuzz;
  b = b + (1.28 - b) * fuzz;

  return vm.Vector4(
    r.clamp(0.45, 1.4).toDouble(),
    g.clamp(0.45, 1.4).toDouble(),
    b.clamp(0.45, 1.4).toDouble(),
    1,
  );
}

class _HeadlessPlantFallback extends StatelessWidget {
  const _HeadlessPlantFallback({required this.plants, super.key});

  final List<PlantVisualParams> plants;

  @override
  Widget build(BuildContext context) {
    final visible = plants.take(3).toList(growable: false);
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            Align(
              alignment: Alignment(_alignmentX(i, visible.length), 0.48),
              child: SizedBox(
                key: Key('tent-3d-plant-slot-$i'),
                width: constraints.maxWidth * 0.22,
                height: constraints.maxHeight * 0.52,
                child: CustomPaint(
                  painter: _ComicPlantFallbackPainter(params: visible[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _alignmentX(int index, int count) => switch (count) {
    1 => 0,
    2 => index == 0 ? -0.34 : 0.34,
    _ => (index - 1) * 0.44,
  };
}

class _ComicPlantFallbackPainter extends CustomPainter {
  const _ComicPlantFallbackPainter({required this.params});

  final PlantVisualParams params;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = params.growthProgress.clamp(0.04, 1).toDouble();
    final stemH =
        size.height *
        (0.14 + 0.72 * progress) *
        params.heightScale.clamp(0.75, 1.15);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.92;
    final topY = (baseY - stemH).clamp(size.height * 0.08, baseY - 6);

    final tint = computePlantTint(params);
    final leafColor = Color.fromARGB(
      255,
      (68 * tint.r).clamp(25, 240).round(),
      (168 * tint.g).clamp(35, 240).round(),
      (56 * tint.b).clamp(20, 230).round(),
    );
    final ink = Paint()
      ..color = const Color(0xFF1F2B1D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Soft soil contact shadow blob.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, baseY),
        width: size.width * 0.34,
        height: 8,
      ),
      Paint()..color = const Color(0x55121814),
    );

    // Stem.
    canvas.drawLine(
      Offset(cx, baseY),
      Offset(cx, topY),
      Paint()
        ..color = const Color(0xFF4F8736)
        ..strokeWidth = 2.4 + 2 * progress
        ..strokeCap = StrokeCap.round,
    );

    // Tiered comic foliage fans (droop tilts leaves downward).
    final tiers = math.max(1, (1 + progress * 4).round());
    final leafFill = Paint()..color = leafColor;
    for (var t = 0; t < tiers; t++) {
      final frac = (t + 1) / (tiers + 0.5);
      final y = baseY - (baseY - topY) * frac;
      final spread =
          size.width *
          (0.16 + 0.32 * progress) *
          (1.15 - frac * 0.55) *
          params.widthScale.clamp(0.8, 1.2);
      final droopDrop = params.droopy * 10;
      for (final side in const <double>[-1, 1]) {
        final oval = Rect.fromCenter(
          center: Offset(cx + side * spread * 0.55, y + droopDrop),
          width: spread,
          height: spread * 0.42,
        );
        canvas
          ..drawOval(oval, leafFill)
          ..drawOval(oval, ink);
      }
    }

    // Swelling apical bud when budMaturity > 0.
    if (params.budMaturity > 0.05) {
      final budR = (4 + 9 * params.budMaturity * params.budScale)
          .clamp(3, 15)
          .toDouble();
      final budColor = Color.lerp(
        const Color(0xFF7BB84A),
        const Color(0xFFD58C38),
        params.budMaturity * 0.65,
      )!;
      canvas
        ..drawCircle(Offset(cx, topY), budR, Paint()..color = budColor)
        ..drawCircle(Offset(cx, topY), budR, ink);
    }
  }

  @override
  bool shouldRepaint(covariant _ComicPlantFallbackPainter oldDelegate) =>
      oldDelegate.params.growthProgress != params.growthProgress ||
      oldDelegate.params.budMaturity != params.budMaturity ||
      oldDelegate.params.droopy != params.droopy ||
      oldDelegate.params.yellowLowerLeaves != params.yellowLowerLeaves;
}
