import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/c01_rig_geometry.dart';
import 'package:material_ui/material_ui.dart';

/// Compact editor for the exact C01 character shown in character selection.
class C01RigEditorPanel extends StatefulWidget {
  const C01RigEditorPanel({required this.onExit, super.key});

  final VoidCallback onExit;

  @override
  State<C01RigEditorPanel> createState() => _C01RigEditorPanelState();
}

class _C01RigEditorPanelState extends State<C01RigEditorPanel>
    with SingleTickerProviderStateMixin {
  static const _rigPath =
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json';

  final _spriteKey = GlobalKey<C01CharacterSpriteState>();
  late final AnimationController _runController;
  late final Future<Map<String, dynamic>> _rigFuture = rootBundle
      .loadString(_rigPath)
      .then((raw) => jsonDecode(raw) as Map<String, dynamic>);

  final Map<String, Map<String, Offset>> _viewOffsets = {};
  final Map<String, Map<String, int>> _viewLayers = {};
  final Map<String, int> _baseLayers = {};
  String _viewMode = 'front_portrait';
  String? _selectedBone;

  Map<String, Offset> get _offsets =>
      _viewOffsets.putIfAbsent(_viewMode, () => <String, Offset>{});

  Map<String, int> get _layers =>
      _viewLayers.putIfAbsent(_viewMode, () => <String, int>{});
  bool _walking = false;
  bool _idle = false;
  bool _animationsEnabled = false;
  double _zoom = 1;

  @override
  void initState() {
    super.initState();
    _runController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
  }

  @override
  void dispose() {
    _runController.dispose();
    super.dispose();
  }

  void _selectBone(String id) {
    setState(() => _selectedBone = id);
  }

  void _selectView(String id) {
    setState(() => _viewMode = id);
  }

  void _nudgeSelected(double dx, double dy) {
    final id = _selectedBone;
    if (id == null) return;
    setState(() {
      _offsets[id] = (_offsets[id] ?? Offset.zero) + Offset(dx, dy);
    });
  }

  void _setLayer(double value) {
    final id = _selectedBone;
    if (id == null) return;
    setState(() => _layers[id] = value.round());
  }

  void _setAnimation(String animation) {
    setState(() => _animationsEnabled = true);
    switch (animation) {
      case 'run':
        setState(() {
          _walking = true;
          _idle = false;
        });
        _spriteKey.currentState?.cancelAction(immediate: true);
        _runController.repeat();
      case 'idle':
        setState(() {
          _walking = false;
          _idle = true;
        });
        _runController.stop();
        _runController.reset();
        _spriteKey.currentState?.cancelAction(immediate: true);
      case 'jump':
        setState(() {
          _walking = false;
          _idle = false;
        });
        _runController.stop();
        _runController.reset();
        _spriteKey.currentState?.playAction('jump');
    }
  }

  void _disableAnimations() {
    _runController
      ..stop()
      ..reset();
    _spriteKey.currentState?.cancelAction(immediate: true);
    setState(() {
      _animationsEnabled = false;
      _walking = false;
      _idle = false;
    });
  }

  Future<void> _export(Map<String, dynamic> rig) async {
    final output = jsonDecode(jsonEncode(rig)) as Map<String, dynamic>;
    final skeleton = output['skeleton'] as Map<String, dynamic>;
    final bones = skeleton['bones_topological_order'] as List<dynamic>;
    final viewModes = output['view_modes'] as Map<String, dynamic>;
    for (final viewEntry in viewModes.entries) {
      final viewId = viewEntry.key;
      final view = viewEntry.value as Map<String, dynamic>;
      final overrides = Map<String, dynamic>.from(
        (view['bone_overrides'] as Map<String, dynamic>?) ?? const {},
      );
      for (final item in bones) {
        final bone = item as Map<String, dynamic>;
        final id = bone['id'] as String;
        final offset = _viewOffsets[viewId]?[id] ?? Offset.zero;
        final layer = _viewLayers[viewId]?[id];
        final existing = Map<String, dynamic>.from(
          (overrides[id] as Map<String, dynamic>?) ?? const {},
        );
        if (offset != Offset.zero || existing.containsKey('base_offset_px')) {
          final baseOffset =
              (existing['base_offset_px'] as List<dynamic>?) ??
              (bone['base_offset_px'] as List<dynamic>? ?? const [0, 0]);
          existing['base_offset_px'] = [
            (baseOffset[0] as num).toDouble() + offset.dx,
            (baseOffset[1] as num).toDouble() + offset.dy,
          ];
        }
        if (layer != null) existing['z_index'] = layer;
        if (existing.isNotEmpty) overrides[id] = existing;
      }
      view['bone_overrides'] = overrides;
    }
    await Clipboard.setData(
      ClipboardData(text: const JsonEncoder.withIndent('  ').convert(output)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:
            // l10n-ignore: Debug rig-calibration editor UI string
            Text('Rig-JSON mit drei Ansichten wurde kopiert.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _rigFuture,
      builder: (context, snapshot) {
        final rig = snapshot.data;
        if (rig == null) {
          return Scaffold(
            body: Center(
              child: snapshot.hasError
                  ?
                    // l10n-ignore: Debug rig-calibration editor UI string
                    Text(
                      'Character-Rig konnte nicht geladen werden: ${snapshot.error}',
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        }

        final bones =
            (rig['skeleton'] as Map<String, dynamic>)['bones_topological_order']
                as List<dynamic>;
        final ids = bones
            .map((bone) => (bone as Map<String, dynamic>)['id'] as String)
            .toList();
        final viewModes = rig['view_modes'] as Map<String, dynamic>;
        final activeView = viewModes[_viewMode] as Map<String, dynamic>;
        final viewBoneOverrides =
            (activeView['bone_overrides'] as Map<String, dynamic>?) ??
            const <String, dynamic>{};
        for (final item in bones) {
          final bone = item as Map<String, dynamic>;
          final id = bone['id'] as String;
          final override =
              (viewBoneOverrides[id] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          _baseLayers[id] = C01RigAssembly.zIndexFor(
            id,
            ((override['z_index'] ?? bone['z_index']) as num).toInt(),
          );
        }
        if (_selectedBone == null && ids.isNotEmpty) {
          _selectedBone = ids.first;
        }
        final selectedId = _selectedBone;
        final baseLayer = selectedId == null
            ? 0
            : (_baseLayers[selectedId] ?? 0);
        final currentLayer = selectedId == null
            ? 0
            : (_layers[selectedId] ?? baseLayer);

        return Scaffold(
          backgroundColor: const Color(0xFF14221D),
          body: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                key: const Key('c01-editor-character-stage'),
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, 0.28),
                    radius: 0.82,
                    colors: [Color(0xFF354D3C), Color(0xFF14221D)],
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const CustomPaint(
                      key: Key('c01-editor-calibration-grid'),
                      painter: _C01EditorCalibrationGridPainter(),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) => Align(
                        alignment: constraints.maxWidth < 520
                            ? const Alignment(-0.4, 0)
                            : Alignment.center,
                        child: AnimatedBuilder(
                          animation: _runController,
                          builder: (context, _) => Transform.scale(
                            scale: _zoom,
                            child: AspectRatio(
                              aspectRatio: 260 / 760,
                              child: C01CharacterSprite(
                                key: _spriteKey,
                                walking: _walking,
                                idleAnimation: _idle,
                                walkPhase: _runController.value * 6.28318,
                                editorMode: true,
                                viewMode: _viewMode,
                                editorOffsets: _offsets,
                                editorLayers: _layers,
                                onEditorSelect: _selectBone,
                                onEditorDrag: (id, delta) {
                                  setState(() {
                                    _selectedBone = id;
                                    _offsets[id] =
                                        (_offsets[id] ?? Offset.zero) + delta;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                bottom: 6,
                child: SizedBox(
                  key: const Key('c01-editor-control-panel'),
                  width: 176,
                  child: Material(
                    color: const Color(0xE6182720),
                    borderRadius: BorderRadius.circular(8),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              key: const Key('c01-editor-exit'),
                              onPressed: widget.onExit,
                              tooltip: 'Editor schließen',
                              constraints: const BoxConstraints.tightFor(
                                width: 24,
                                height: 24,
                              ),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close, size: 17),
                              color: const Color(0xFFF2E8D0),
                            ),
                          ),
                          _animationButton(
                            key: const Key('c01-editor-animation-toggle'),
                            label: _animationsEnabled
                                ? 'Animation AUS'
                                : 'Animation AN',
                            selected: _animationsEnabled,
                            onPressed: _animationsEnabled
                                ? _disableAnimations
                                : () => _setAnimation('idle'),
                          ),
                          const SizedBox(height: 3),
                          _animationButton(
                            key: const Key('c01-editor-run'),
                            label: 'Laufen',
                            selected: _walking,
                            onPressed: () => _setAnimation('run'),
                          ),
                          const SizedBox(height: 3),
                          _animationButton(
                            key: const Key('c01-editor-idle'),
                            label: 'Idle',
                            selected: _idle,
                            onPressed: () => _setAnimation('idle'),
                          ),
                          const SizedBox(height: 3),
                          _animationButton(
                            key: const Key('c01-editor-jump'),
                            label: 'Springen',
                            selected: false,
                            onPressed: () => _setAnimation('jump'),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            key: const Key('c01-editor-view-selection'),
                            initialValue: _viewMode,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Ansicht',
                              labelStyle: TextStyle(fontSize: 9),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 5,
                              ),
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(
                              color: Color(0xFFF2E8D0),
                              fontSize: 9,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'front_portrait',
                                child:
                                    // l10n-ignore: Debug rig-calibration editor UI string
                                    Text('Vorne'),
                              ),
                              DropdownMenuItem(
                                value: 'side_profile',
                                child:
                                    // l10n-ignore: Debug rig-calibration editor UI string
                                    Text('Seite'),
                              ),
                              DropdownMenuItem(
                                value: 'back',
                                child:
                                    // l10n-ignore: Debug rig-calibration editor UI string
                                    Text('Hinten'),
                              ),
                            ],
                            onChanged: (id) {
                              if (id != null) _selectView(id);
                            },
                          ),
                          const SizedBox(height: 2),
                          // l10n-ignore: Debug rig-calibration editor UI string
                          Text(
                            'Δ ${(_offsets[selectedId]?.dx ?? 0).toStringAsFixed(0)} / ${(_offsets[selectedId]?.dy ?? 0).toStringAsFixed(0)} px',
                            key: const Key('c01-editor-offset-readout'),
                            style: const TextStyle(
                              color: Color(0xFFB9D18D),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          _nudgeRow(
                            up: () => _nudgeSelected(0, -1),
                            left: () => _nudgeSelected(-1, 0),
                            down: () => _nudgeSelected(0, 1),
                            right: () => _nudgeSelected(1, 0),
                          ),
                          // l10n-ignore: Debug rig-calibration editor UI string
                          const Text(
                            '1 Druck = 1 px',
                            style: TextStyle(
                              color: Color(0xFFD8E1D1),
                              fontSize: 8,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.zoom_out,
                                size: 14,
                                color: Color(0xFFF2E8D0),
                              ),
                              Expanded(
                                child: Slider(
                                  key: const Key('c01-editor-zoom'),
                                  min: 0.6,
                                  max: 3.5,
                                  divisions: 58,
                                  value: _zoom,
                                  label: '${(_zoom * 100).round()}%',
                                  onChanged: (value) =>
                                      setState(() => _zoom = value),
                                ),
                              ),
                              const Icon(
                                Icons.zoom_in,
                                size: 14,
                                color: Color(0xFFF2E8D0),
                              ),
                            ],
                          ),
                          // l10n-ignore: Debug rig-calibration editor UI string
                          Text(
                            '${(_zoom * 100).round()}%',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Color(0xFFF2E8D0),
                              fontSize: 9,
                            ),
                          ),
                          DropdownButtonFormField<String>(
                            key: const Key('c01-editor-layer-selection'),
                            initialValue: selectedId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Körperteil',
                              labelStyle: TextStyle(fontSize: 9),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 5,
                              ),
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(
                              color: Color(0xFFF2E8D0),
                              fontSize: 9,
                            ),
                            items: [
                              for (final id in ids)
                                DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    id,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (id) {
                              if (id != null) _selectBone(id);
                            },
                          ),
                          const SizedBox(height: 3),
                          // l10n-ignore: Debug rig-calibration editor UI string
                          Text(
                            'Ebene: $currentLayer',
                            key: const Key('c01-editor-current-layer'),
                            style: const TextStyle(
                              color: Color(0xFFF2E8D0),
                              fontSize: 9,
                            ),
                          ),
                          Slider(
                            key: const Key('c01-editor-layer-correction'),
                            min: -20,
                            max: 100,
                            divisions: 120,
                            value: currentLayer.clamp(-20, 100).toDouble(),
                            onChanged: selectedId == null ? null : _setLayer,
                          ),
                          // l10n-ignore: Debug rig-calibration editor UI string
                          Text(
                            'Aktiv: ${selectedId ?? '—'}',
                            key: const Key('c01-editor-selected-part'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFF2E8D0),
                              fontSize: 8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 24,
                            child: FilledButton(
                              key: const Key('c01-editor-export'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                textStyle: const TextStyle(fontSize: 9),
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => _export(rig),
                              child:
                                  // l10n-ignore: Debug rig-calibration editor UI string
                                  const Text('JSON EXPORT'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _nudgeRow({
    required VoidCallback up,
    required VoidCallback left,
    required VoidCallback down,
    required VoidCallback right,
  }) {
    Widget control(String key, IconData icon, VoidCallback action) => SizedBox(
      width: 22,
      height: 21,
      child: IconButton(
        key: Key(key),
        onPressed: action,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          foregroundColor: const Color(0xFFF2E8D0),
          backgroundColor: const Color(0xFF354D3C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
            side: const BorderSide(color: Color(0xFFB9D18D)),
          ),
        ),
        icon: Icon(icon, size: 14),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        control('c01-editor-nudge-left', Icons.chevron_left, left),
        const SizedBox(width: 3),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            control('c01-editor-nudge-up', Icons.keyboard_arrow_up, up),
            const SizedBox(height: 2),
            control('c01-editor-nudge-down', Icons.keyboard_arrow_down, down),
          ],
        ),
        const SizedBox(width: 3),
        control('c01-editor-nudge-right', Icons.chevron_right, right),
      ],
    );
  }

  Widget _animationButton({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        key: key,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFF2E8D0),
          side: const BorderSide(color: Color(0xFFB9D18D)),
          backgroundColor: selected
              ? Theme.of(context).colorScheme.secondaryContainer
              : null,
          padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 2),
          minimumSize: const Size(0, 22),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          textStyle: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _C01EditorCalibrationGridPainter extends CustomPainter {
  const _C01EditorCalibrationGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = const Color(0x337F9B83)
      ..strokeWidth = 0.55;
    final major = Paint()
      ..color = const Color(0x668FAE91)
      ..strokeWidth = 0.9;
    final axis = Paint()
      ..color = const Color(0x99D4DDAF)
      ..strokeWidth = 1.1;

    for (var x = 0.0; x <= size.width; x += 10) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        x % 50 == 0 ? major : minor,
      );
    }
    for (var y = 0.0; y <= size.height; y += 10) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        y % 50 == 0 ? major : minor,
      );
    }
    final centerX = size.width / 2;
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, size.height), axis);
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axis,
    );

    const labelStyle = TextStyle(
      color: Color(0xFFD8E1D1),
      fontSize: 8,
      fontWeight: FontWeight.w700,
      shadows: [Shadow(color: Color(0xCC101A17), blurRadius: 2)],
    );
    for (var x = 0.0; x <= size.width; x += 50) {
      final label = TextPainter(
        text: TextSpan(text: x.toInt().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(x + 2, 2));
    }
    for (var y = 0.0; y <= size.height; y += 50) {
      final label = TextPainter(
        text: TextSpan(text: y.toInt().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(2, y + 2));
    }
    final legend = TextPainter(
      text: const TextSpan(
        text: 'GRID 10 px  |  MAJOR 50 px',
        style: TextStyle(
          color: Color(0xFFE1E9D7),
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
          shadows: [Shadow(color: Color(0xEE101A17), blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 8);
    legend.paint(canvas, Offset(4, size.height - legend.height - 4));
  }

  @override
  bool shouldRepaint(covariant _C01EditorCalibrationGridPainter oldDelegate) =>
      false;
}
