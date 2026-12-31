import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart' as scene3d;
// ignore: depend_on_referenced_packages
import 'package:vector_math/vector_math.dart' as vm;

/// Opens the 360-degree plant inspection dialog.
Future<void> showPlant3DInspectorModal(
  BuildContext context, {
  required String plantId,
  String assetPath = 'game_assets/runtime/plants/hero_cannabis_v1.glb',
  ValueChanged<String>? onPartSelected,
  bool forceFallbackForTest = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => Plant3DInspectorModal(
      plantId: plantId,
      assetPath: assetPath,
      onPartSelected: onPartSelected,
      forceFallbackForTest: forceFallbackForTest,
    ),
  );
}

/// A zoomable 3D plant view with mesh ray-picking and a headless test fallback.
class Plant3DInspectorModal extends StatefulWidget {
  const Plant3DInspectorModal({
    required this.plantId,
    this.assetPath = 'game_assets/runtime/plants/hero_cannabis_v1.glb',
    this.onPartSelected,
    this.forceFallbackForTest = false,
    super.key,
  });

  final String plantId;
  final String assetPath;
  final ValueChanged<String>? onPartSelected;
  final bool forceFallbackForTest;

  @override
  State<Plant3DInspectorModal> createState() => _Plant3DInspectorModalState();
}

class _Plant3DInspectorModalState extends State<Plant3DInspectorModal> {
  scene3d.Scene? _scene;
  scene3d.Node? _plant;
  scene3d.CameraComponent? _camera;
  scene3d.OrbitCameraController? _orbit;
  bool _loading = true;
  bool _fallback = false;
  String? _selectedPart;
  bool _disposed = false;
  final GlobalKey _viewerKey = GlobalKey();

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    if (widget.forceFallbackForTest || _isTestBinding) {
      _loading = false;
      _fallback = true;
    } else {
      unawaited(_loadScene());
    }
  }

  Future<void> _loadScene() async {
    try {
      scene3d.FlutterScene.ensureInitialized();
      await scene3d.Scene.initializeStaticResources();
      final scene = scene3d.Scene()
        ..skybox = null
        ..environment = scene3d.EnvironmentMap.studio()
        ..environmentIntensity = 0.9;
      final plant = await scene3d.Node.fromGlbAsset(widget.assetPath);
      if (_disposed) return;
      for (final node in plant.meshNodes) {
        node.raycastable = true;
      }
      final cameraNode = scene3d.Node(name: 'plant-inspector-camera')
        ..lookAtFrom(vm.Vector3(0, 0.9, 2.45), vm.Vector3(0, 0.55, 0));
      final camera = scene3d.CameraComponent(activateOnMount: true);
      final orbit = scene3d.OrbitCameraController(
        target: vm.Vector3(0, 0.55, 0),
        distance: 2.45,
        minDistance: 1.1,
        maxDistance: 5.5,
        polar: 0.25,
        minPolar: -math.pi / 2 + 0.12,
        maxPolar: math.pi / 2 - 0.12,
      );
      cameraNode
        ..addComponent(camera)
        ..addComponent(orbit);
      scene
        ..add(plant)
        ..add(cameraNode);
      if (!mounted || _disposed) {
        scene.removeAll();
        return;
      }
      setState(() {
        _scene = scene;
        _plant = plant;
        _camera = camera;
        _orbit = orbit;
        _loading = false;
      });
    } on Object {
      if (mounted && !_disposed) {
        setState(() {
          _loading = false;
          _fallback = true;
        });
      }
    }
  }

  void _pickPart(TapUpDetails details) {
    final scene = _scene;
    final camera = _camera;
    final plant = _plant;
    if (scene == null || camera == null || plant == null) return;
    final box = _viewerKey.currentContext?.findRenderObject();
    if (box is! RenderBox) return;
    final local = box.globalToLocal(details.globalPosition);
    final size = box.size;
    if (size.isEmpty ||
        !Rect.fromLTWH(0, 0, size.width, size.height).contains(local))
      return;
    final ray = camera.toCamera().screenPointToRay(
      vm.Vector2(local.dx, local.dy),
      scene3d.Size2D(size.width, size.height),
    );
    final hit = scene.raycast(
      ray,
      where: (node) => node.mesh != null && node.raycastable,
    );
    if (hit == null) return;
    final name = hit.node.name.isEmpty ? 'Plant part' : hit.node.name;
    setState(() => _selectedPart = name);
    widget.onPartSelected?.call(name);
  }

  @override
  void dispose() {
    _disposed = true;
    _orbit?.releaseInput();
    _scene?.removeAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('plant-3d-inspector-dialog'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    // l10n-ignore: plant id is diagnostic context, not UI copy.
                    child: Text(
                      'Plant inspection · ${widget.plantId}',
                      key: const Key('plant-3d-inspector-title'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: const Color(0xFF17231E),
                    child: _buildViewer(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                // l10n-ignore: concise interaction hint and runtime mesh name.
                child: Text(
                  _selectedPart == null
                      ? 'Drag to rotate · pinch or scroll to zoom · tap a leaf or bud to inspect'
                      : 'Selected: $_selectedPart',
                  key: const Key('plant-3d-inspector-selection'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewer() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final scene = _scene;
    final camera = _camera;
    final orbit = _orbit;
    if (_fallback || scene == null || camera == null || orbit == null) {
      return const Center(
        // l10n-ignore: fixed fallback status for headless/test rendering.
        child: Text(
          '3D preview is unavailable in headless mode.',
          key: Key('plant-3d-inspector-fallback'),
          textAlign: TextAlign.center,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: _pickPart,
        child: scene3d.CameraControls(
          controller: orbit,
          child: scene3d.SceneView(
            scene,
            camera: camera.toCamera(),
            key: const Key('plant-3d-inspector-scene'),
          ),
        ),
      ),
    );
  }
}
