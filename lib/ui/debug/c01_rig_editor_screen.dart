import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/c01_rig_geometry.dart';

/// Compact editor for the exact C01 character shown in character selection.
class C01RigEditorScreen extends StatefulWidget {
  const C01RigEditorScreen({super.key});

  @override
  State<C01RigEditorScreen> createState() => _C01RigEditorScreenState();
}

class _C01RigEditorScreenState extends State<C01RigEditorScreen>
    with SingleTickerProviderStateMixin {
  static const _rigPath =
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json';

  final _spriteKey = GlobalKey<C01CharacterSpriteState>();
  late final AnimationController _runController;
  late final Future<Map<String, dynamic>> _rigFuture = rootBundle
      .loadString(_rigPath)
      .then((raw) => jsonDecode(raw) as Map<String, dynamic>);

  final Map<String, Offset> _offsets = {};
  final Map<String, int> _layers = {};
  final Map<String, int> _baseLayers = {};
  String? _selectedBone;
  bool _editorMode = false;
  bool _walking = false;
  bool _idle = true;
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

  void _setLayer(double value) {
    final id = _selectedBone;
    if (id == null) return;
    setState(() => _layers[id] = value.round());
  }

  void _setAnimation(String animation) {
    switch (animation) {
      case 'run':
        setState(() {
          _walking = true;
          _idle = false;
        });
        _spriteKey.currentState?.cancelAction(immediate: true);
        _runController.repeat();
        break;
      case 'idle':
        setState(() {
          _walking = false;
          _idle = true;
        });
        _runController.stop();
        _runController.reset();
        _spriteKey.currentState?.cancelAction(immediate: true);
        break;
      case 'jump':
        setState(() {
          _walking = false;
          _idle = false;
        });
        _runController.stop();
        _runController.reset();
        _spriteKey.currentState?.playAction('jump');
        break;
    }
  }

  Future<void> _export(Map<String, dynamic> rig) async {
    final output = jsonDecode(jsonEncode(rig)) as Map<String, dynamic>;
    final skeleton = output['skeleton'] as Map<String, dynamic>;
    final bones = skeleton['bones_topological_order'] as List<dynamic>;
    for (final item in bones) {
      final bone = item as Map<String, dynamic>;
      final id = bone['id'] as String;
      final baseOffset =
          bone['base_offset_px'] as List<dynamic>? ?? const [0, 0];
      final offset = _offsets[id] ?? Offset.zero;
      bone['base_offset_px'] = [
        (baseOffset[0] as num).toDouble() + offset.dx,
        (baseOffset[1] as num).toDouble() + offset.dy,
      ];
      if (_layers.containsKey(id)) {
        bone['editor_z_index'] = _layers[id];
      }
    }
    await Clipboard.setData(
      ClipboardData(text: const JsonEncoder.withIndent('  ').convert(output)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rig-JSON wurde kopiert.')),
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
            appBar: AppBar(title: const Text('C01 Character Editor')),
            body: Center(
              child: snapshot.hasError
                  ? Text(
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
        for (final item in bones) {
          final bone = item as Map<String, dynamic>;
          final id = bone['id'] as String;
          _baseLayers[id] = C01RigAssembly.zIndexFor(
            id,
            (bone['z_index'] as num).toInt(),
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
          appBar: AppBar(
            title: const Text('C01 Character Editor'),
            actions: const [],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stage = Container(
                  key: const Key('c01-editor-character-stage'),
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, 0.28),
                      radius: 0.82,
                      colors: [Color(0xFF354D3C), Color(0xFF14221D)],
                    ),
                  ),
                  child: ClipRect(
                    child: Center(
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
                              editorMode: _editorMode,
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
                );

                final controls = SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          key: const Key('c01-editor-mode-toggle'),
                          onPressed: () =>
                              setState(() => _editorMode = !_editorMode),
                          icon: Icon(
                            _editorMode ? Icons.edit_off : Icons.edit,
                          ),
                          label: Text(
                            _editorMode
                                ? 'Editor-Modus aktiv'
                                : 'Editor-Modus aktivieren',
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _animationButton(
                              key: const Key('c01-editor-run'),
                              label: 'Laufen',
                              selected: _walking,
                              onPressed: () => _setAnimation('run'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _animationButton(
                              key: const Key('c01-editor-idle'),
                              label: 'Idle',
                              selected: _idle,
                              onPressed: () => _setAnimation('idle'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _animationButton(
                              key: const Key('c01-editor-jump'),
                              label: 'Springen',
                              selected: false,
                              onPressed: () => _setAnimation('jump'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.zoom_out, size: 18),
                          Expanded(
                            child: Slider(
                              key: const Key('c01-editor-zoom'),
                              min: 0.6,
                              max: 2.2,
                              divisions: 32,
                              value: _zoom,
                              label: '${(_zoom * 100).round()}%',
                              onChanged: (value) =>
                                  setState(() => _zoom = value),
                            ),
                          ),
                          const Icon(Icons.zoom_in, size: 18),
                          SizedBox(
                            width: 44,
                            child: Text('${(_zoom * 100).round()}%'),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              key: const Key('c01-editor-layer-selection'),
                              value: selectedId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Körperteil / Bildebene',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                for (final id in ids)
                                  DropdownMenuItem(value: id, child: Text(id)),
                              ],
                              onChanged: (id) {
                                if (id != null) _selectBone(id);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Ebene'),
                              Text(
                                '$currentLayer',
                                key: const Key('c01-editor-current-layer'),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Slider(
                        key: const Key('c01-editor-layer-correction'),
                        min: -20,
                        max: 100,
                        divisions: 120,
                        value: currentLayer.clamp(-20, 100).toDouble(),
                        label: 'Ebene $currentLayer',
                        onChanged: selectedId == null ? null : _setLayer,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Ausgewähltes Körperteil: ${selectedId ?? '—'}',
                          key: const Key('c01-editor-selected-part'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('c01-editor-export'),
                          onPressed: () => _export(rig),
                          icon: const Icon(Icons.data_object),
                          label: const Text('JSON EXPORT'),
                        ),
                      ),
                    ],
                  ),
                );

                final controlPanel = Material(
                  color: const Color(0xFF182720),
                  child: controls,
                );

                if (constraints.maxWidth >= 700) {
                  return Row(
                    children: [
                      Expanded(child: stage),
                      SizedBox(
                        width: 360,
                        height: constraints.maxHeight,
                        child: controlPanel,
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    Expanded(child: stage),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * 0.58,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: controlPanel,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _animationButton({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      key: key,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected
            ? Theme.of(context).colorScheme.secondaryContainer
            : null,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
