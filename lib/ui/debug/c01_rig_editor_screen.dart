import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';

/// Temporary emergency tool for correcting the C01 cut-out rig.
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
  final _angleController = TextEditingController(text: '0');
  final _layerController = TextEditingController(text: '0');
  late final AnimationController _walkController;
  late final Future<Map<String, dynamic>> _rigFuture = rootBundle
      .loadString(_rigPath)
      .then((raw) => jsonDecode(raw) as Map<String, dynamic>);

  final Map<String, Offset> _offsets = {};
  final Map<String, double> _angles = {};
  final Map<String, int> _layers = {};
  final Map<String, int> _baseLayers = {};
  String? _selectedBone;
  bool _walking = false;

  @override
  void initState() {
    super.initState();
    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _angleController.dispose();
    _layerController.dispose();
    _walkController.dispose();
    super.dispose();
  }

  void _selectBone(String id) {
    setState(() {
      _selectedBone = id;
      _angleController.text = (_angles[id] ?? 0).toStringAsFixed(1);
      _layerController.text = (_layers[id] ?? _baseLayers[id] ?? 0).toString();
    });
  }

  void _setAngle(String value) {
    final angle = double.tryParse(value);
    if (_selectedBone == null || angle == null) return;
    setState(() => _angles[_selectedBone!] = angle);
  }

  void _setLayer(String value) {
    final layer = int.tryParse(value);
    if (_selectedBone == null || layer == null) return;
    setState(() => _layers[_selectedBone!] = layer);
  }

  Future<void> _export(Map<String, dynamic> rig) async {
    final output = Map<String, dynamic>.from(rig);
    output['editor_overrides'] = {
      'offsets_px': {
        for (final entry in _offsets.entries)
          entry.key: [entry.value.dx, entry.value.dy],
      },
      'rotation_degrees': _angles,
      'z_index': _layers,
    };
    await Clipboard.setData(
      ClipboardData(text: const JsonEncoder.withIndent('  ').convert(output)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rig-JSON in die Zwischenablage kopiert.')),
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
            appBar: AppBar(title: const Text('C01 Rig Notfall-Editor')),
            body: Center(
              child: snapshot.hasError
                  ? Text('Rig konnte nicht geladen werden: ${snapshot.error}')
                  : const CircularProgressIndicator(),
            ),
          );
        }
        final bones = (rig['skeleton'] as Map<String, dynamic>)['bones_topological_order']
            as List<dynamic>;
        final ids = bones
            .map((bone) => (bone as Map<String, dynamic>)['id'] as String)
            .toList();
        for (final item in bones) {
          final bone = item as Map<String, dynamic>;
          _baseLayers[bone['id'] as String] = (bone['z_index'] as num).toInt();
        }
        if (_selectedBone == null && ids.isNotEmpty) {
          _selectedBone = ids.first;
          _layerController.text = _baseLayers[_selectedBone]!.toString();
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('C01 Rig Notfall-Editor'),
            actions: [
              TextButton(
                onPressed: () => _export(rig),
                child: const Text('JSON KOPIEREN'),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF777777),
                  child: InteractiveViewer(
                    panEnabled: false,
                    scaleEnabled: true,
                    minScale: 0.5,
                    maxScale: 4,
                    boundaryMargin: const EdgeInsets.all(240),
                    child: SizedBox(
                      width: 360,
                      height: 700,
                      child: AnimatedBuilder(
                        animation: _walkController,
                        builder: (context, _) => C01CharacterSprite(
                          key: _spriteKey,
                          walking: _walking,
                          idleAnimation: !_walking,
                          walkPhase: _walkController.value * 6.28318,
                          editorMode: true,
                          editorOffsets: _offsets,
                          editorAngles: _angles,
                          editorLayers: _layers,
                          onEditorSelect: _selectBone,
                          onEditorDrag: (id, delta) {
                            setState(() {
                              _selectedBone = id;
                              _offsets[id] = (_offsets[id] ?? Offset.zero) + delta;
                              _angleController.text =
                                  (_angles[id] ?? 0).toStringAsFixed(1);
                              _layerController.text =
                                  (_layers[id] ?? _baseLayers[id] ?? 0).toString();
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DropdownButton<String>(
                      value: _selectedBone,
                      items: [
                        for (final id in ids)
                          DropdownMenuItem(value: id, child: Text(id)),
                      ],
                      onChanged: (id) {
                        if (id != null) _selectBone(id);
                      },
                    ),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _angleController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Winkel °'),
                        onChanged: _setAngle,
                      ),
                    ),
                    SizedBox(
                      width: 85,
                      child: TextField(
                        controller: _layerController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Layer'),
                        onChanged: _setLayer,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _walking = false);
                        _walkController.stop();
                        _spriteKey.currentState?.cancelAction(immediate: true);
                      },
                      child: const Text('Idle'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _walking = true);
                        _walkController.repeat();
                      },
                      child: const Text('Walk'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _walking = false);
                        _walkController.stop();
                        _spriteKey.currentState?.playAction('interact_reach');
                      },
                      child: const Text('Greifen'),
                    ),
                    ElevatedButton(
                      onPressed: () => _export(rig),
                      child: const Text('Export'),
                    ),
                  ],
                ),
              ),
              if (_selectedBone != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Ausgewählt: $_selectedBone | Offset: '
                    '${(_offsets[_selectedBone] ?? Offset.zero).dx.toStringAsFixed(1)}, '
                    '${(_offsets[_selectedBone] ?? Offset.zero).dy.toStringAsFixed(1)}',
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
