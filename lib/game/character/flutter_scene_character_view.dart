import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_scene/scene.dart' as scene3d;
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:material_ui/material_ui.dart';
// vector_math is transitively pinned via flutter_scene (lockfile unchanged).
// ignore: depend_on_referenced_packages
import 'package:vector_math/vector_math.dart' as vm;

/// Canonical asset path for the rigged & textured 3D character GLB (TRELLIS.2).
const String texturedCharacterGlbAssetPath =
    'game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb';

/// Maps a gameplay [actionId] to the matching animation name inside
/// `c01_trellis2_v1.glb`.
String resolveTexturedGlbClipName(String actionId) => switch (actionId) {
  'walk' => 'Walk_Loop',
  'walk_formal' => 'Walk_Formal_Loop',
  'jog' || 'run' => 'Jog_Fwd_Loop',
  'sprint' => 'Sprint_Loop',
  'crouch' || 'crouch_idle' => 'Crouch_Idle_Loop',
  'crouch_walk' => 'Crouch_Fwd_Loop',
  'interact' ||
  'interact_reach' ||
  'use_tool' ||
  'place' ||
  'inspect' => 'Interact',
  'pickup' ||
  'pickup_table' ||
  'plant_seed' ||
  'water' ||
  'water_plant' => 'PickUp_Table',
  'harvest' || 'fixing' || 'fixing_kneeling' => 'Fixing_Kneeling',
  'push' || 'carry' => 'Push_Loop',
  'sit' || 'sit_enter' => 'Sitting_Enter',
  'sit_idle' || 'drive' || 'driving' => 'Sitting_Idle_Loop',
  'sit_talking' => 'Sitting_Talking_Loop',
  'sit_exit' => 'Sitting_Exit',
  'dance' || 'celebrate' => 'Dance_Loop',
  'jump' => 'Jump_Loop',
  'roll' => 'Roll',
  'wave' || 'wait' || 'waiting' || 'idle_talking' => 'Idle_Talking_Loop',
  _ => 'Idle_Loop',
};

/// Transparent `flutter_scene` 3D character renderer for
/// [texturedCharacterGlbAssetPath].
///
/// Renders [fallback] while loading, under headless `flutter test` bindings, or
/// if GPU initialization is unavailable on the device.
class FlutterSceneCharacterView extends StatefulWidget {
  /// Creates a GPU-accelerated 3D character view with a deterministic fallback.
  const FlutterSceneCharacterView({
    required this.animationActionId,
    required this.yawDegrees,
    required this.fallback,
    this.assetPath = texturedCharacterGlbAssetPath,
    this.forceFallbackForTest = false,
    super.key,
  });

  /// Current gameplay animation action ID (e.g. `idle`, `walk`, `interact`).
  final String animationActionId;

  /// Character facing yaw in degrees.
  final double yawDegrees;

  /// Fallback widget shown in headless tests or before GPU scene init completes.
  final Widget fallback;

  /// Bundled GLB asset path.
  final String assetPath;

  /// Forces [fallback] in widget tests.
  final bool forceFallbackForTest;

  @override
  State<FlutterSceneCharacterView> createState() =>
      _FlutterSceneCharacterViewState();
}

class _FlutterSceneCharacterViewState extends State<FlutterSceneCharacterView> {
  static Future<scene3d.Node>? _cachedTemplateFuture;
  static String? _cachedTemplatePath;

  scene3d.Scene? _scene;
  scene3d.Node? _characterNode;
  scene3d.AnimationClip? _activeClip;
  String? _activeClipName;
  String? _fallbackReason;
  bool _sceneReady = false;
  bool _useFallback = false;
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
  void didUpdateWidget(covariant FlutterSceneCharacterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_useFallback || !_sceneReady) return;
    if (oldWidget.yawDegrees != widget.yawDegrees) {
      _applyTransform();
    }
    if (oldWidget.animationActionId != widget.animationActionId) {
      _syncAnimationClip();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _activeClip?.stop();
    _activeClip = null;
    _scene?.removeAll();
    _characterNode = null;
    _scene = null;
    super.dispose();
  }

  static Future<scene3d.Node> _loadTemplate(String assetPath) {
    if (_cachedTemplatePath != assetPath || _cachedTemplateFuture == null) {
      _cachedTemplatePath = assetPath;
      _cachedTemplateFuture = scene3d.Node.fromGlbAsset(assetPath);
    }
    return _cachedTemplateFuture!;
  }

  Future<void> _initScene() async {
    try {
      scene3d.FlutterScene.ensureInitialized();
      final scene = scene3d.Scene();
      _scene = scene;
      await scene3d.Scene.initializeStaticResources();
      if (_disposed) return;

      scene
        ..skybox = null
        ..environment = scene3d.EnvironmentMap.studio()
        ..environmentIntensity = 0.95
        ..directionalLight = scene3d.DirectionalLight(
          direction: vm.Vector3(-0.35, -0.75, -0.55),
          color: vm.Vector3(1, 0.98, 0.95),
          intensity: 2.5,
        );

      final template = await _loadTemplate(widget.assetPath);
      if (_disposed) return;

      final instance = template.clone();
      _characterNode = instance;
      _applyTransform();
      _syncAnimationClip();
      scene.add(instance);
      _sceneReady = true;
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

  void _applyTransform() {
    final node = _characterNode;
    if (node == null) return;
    final yawRad = widget.yawDegrees * math.pi / 180;
    node.localTransform = vm.Matrix4.rotationY(yawRad);
  }

  void _syncAnimationClip() {
    final node = _characterNode;
    if (node == null) return;
    final desired = resolveTexturedGlbClipName(widget.animationActionId);
    if (_activeClipName == desired && _activeClip != null) return;

    final anim =
        node.findAnimationByName(desired) ??
        node.findAnimationByName('Idle_Loop');
    if (anim == null) return;

    _activeClip?.stop();
    _activeClipName = desired;
    _activeClip = node.createAnimationClip(anim)
      ..loop = true
      ..playbackTimeScale = 1
      ..weight = 1
      ..play();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (_useFallback) {
      if (kSceneInspectorAvailable && _fallbackReason != null) {
        return Stack(
          fit: StackFit.expand,
          children: [
            widget.fallback,
            Positioned(
              left: 2,
              right: 2,
              bottom: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xDD202020),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Text(
                    _fallbackReason!,
                    key: const Key('c01-character-fallback-reason'),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 8),
                  ),
                ),
              ),
            ),
          ],
        );
      }
      return widget.fallback;
    }
    if (!_sceneReady || scene == null) {
      // Avoid flashing the legacy placeholder mesh while the TRELLIS.2 GLB loads.
      return const SizedBox.expand(key: Key('c01-character-loading'));
    }

    return IgnorePointer(
      child: scene3d.SceneView(
        scene,
        key: const Key('c01-textured-3d-scene'),
        camera: scene3d.PerspectiveCamera(
          fovRadiansY: 36 * math.pi / 180,
          position: vm.Vector3(0, 1.05, 3.35),
          target: vm.Vector3(0, 0.98, 0),
        ),
      ),
    );
  }
}
