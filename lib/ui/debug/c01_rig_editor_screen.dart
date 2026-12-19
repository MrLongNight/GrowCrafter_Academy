import 'dart:convert';
import 'dart:math' as math;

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
  final _offsetXController = TextEditingController(text: '0');
  final _offsetYController = TextEditingController(text: '0');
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
    _offsetXController.dispose();
    _offsetYController.dispose();
    _walkController.dispose();
    super.dispose();
  }

  void _syncSelectedFields(String id) {
    _selectedBone = id;
    _angleController.text = (_angles[id] ?? 0).toStringAsFixed(1);
    _layerController.text = (_layers[id] ?? _baseLayers[id] ?? 0).toString();
    final offset = _offsets[id] ?? Offset.zero;
    _offsetXController.text = offset.dx.toStringAsFixed(1);
    _offsetYController.text = offset.dy.toStringAsFixed(1);
  }

  void _selectBone(String id) {
    setState(() => _syncSelectedFields(id));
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

  void _setOffsetX(String value) {
    final x = double.tryParse(value);
    if (_selectedBone == null || x == null) return;
    final current = _offsets[_selectedBone!] ?? Offset.zero;
    setState(() => _offsets[_selectedBone!] = Offset(x, current.dy));
  }

  void _setOffsetY(String value) {
    final y = double.tryParse(value);
    if (_selectedBone == null || y == null) return;
    final current = _offsets[_selectedBone!] ?? Offset.zero;
    setState(() => _offsets[_selectedBone!] = Offset(current.dx, y));
  }

  void _resetSelected() {
    final id = _selectedBone;
    if (id == null) return;
    setState(() {
      _offsets.remove(id);
      _angles.remove(id);
      _layers.remove(id);
      _syncSelectedFields(id);
    });
  }

  void _resetAll() {
    setState(() {
      _offsets.clear();
      _angles.clear();
      _layers.clear();
      if (_selectedBone != null) _syncSelectedFields(_selectedBone!);
    });
  }

  Future<void> _importFromClipboard(Map<String, dynamic> baseRig) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text;
    if (raw == null || raw.trim().isEmpty) {
      _showMessage('Zwischenablage enthält kein Rig-JSON.');
      return;
    }
    try {
      final imported = jsonDecode(raw) as Map<String, dynamic>;
      final importedBones =
          ((imported['skeleton']
                  as Map<String, dynamic>)['bones_topological_order']
              as List<dynamic>);
      final importedById = {
        for (final item in importedBones)
          (item as Map<String, dynamic>)['id'] as String: item,
      };
      final baseBones =
          ((baseRig['skeleton']
                  as Map<String, dynamic>)['bones_topological_order']
              as List<dynamic>);
      final nextOffsets = <String, Offset>{};
      final nextAngles = <String, double>{};
      final nextLayers = <String, int>{};
      for (final item in baseBones) {
        final base = item as Map<String, dynamic>;
        final id = base['id'] as String;
        final candidate = importedById[id];
        if (candidate is! Map<String, dynamic>) continue;
        final baseOffset =
            base['base_offset_px'] as List<dynamic>? ?? const [0, 0];
        final importedOffset =
            candidate['base_offset_px'] as List<dynamic>? ?? baseOffset;
        final dx =
            (importedOffset[0] as num).toDouble() -
            (baseOffset[0] as num).toDouble();
        final dy =
            (importedOffset[1] as num).toDouble() -
            (baseOffset[1] as num).toDouble();
        if (dx != 0 || dy != 0) nextOffsets[id] = Offset(dx, dy);
        final baseAngle = (base['rotation_offset_deg'] as num? ?? 0).toDouble();
        final importedAngle =
            (candidate['rotation_offset_deg'] as num? ?? baseAngle).toDouble();
        if (importedAngle != baseAngle)
          nextAngles[id] = importedAngle - baseAngle;
        final baseLayer = (base['z_index'] as num).toInt();
        final importedLayer = (candidate['editor_z_index'] as num? ?? baseLayer)
            .toInt();
        if (importedLayer != baseLayer) nextLayers[id] = importedLayer;
      }
      setState(() {
        _offsets
          ..clear()
          ..addAll(nextOffsets);
        _angles
          ..clear()
          ..addAll(nextAngles);
        _layers
          ..clear()
          ..addAll(nextLayers);
        if (_selectedBone != null) _syncSelectedFields(_selectedBone!);
      });
      _showMessage('Rig-Korrekturen geladen.');
    } on Object catch (error) {
      _showMessage('Rig-JSON konnte nicht gelesen werden: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export(Map<String, dynamic> rig) async {
    final output = jsonDecode(jsonEncode(rig)) as Map<String, dynamic>;
    final bones =
        ((output['skeleton'] as Map<String, dynamic>)['bones_topological_order']
            as List<dynamic>);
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
      bone['rotation_offset_deg'] =
          (bone['rotation_offset_deg'] as num? ?? 0).toDouble() +
          (_angles[id] ?? 0);
      if (_layers.containsKey(id)) bone['editor_z_index'] = _layers[id];
    }
    output.remove('editor_overrides');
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
        final bones =
            (rig['skeleton'] as Map<String, dynamic>)['bones_topological_order']
                as List<dynamic>;
        final ids = bones
            .map((bone) => (bone as Map<String, dynamic>)['id'] as String)
            .toList();
        for (final item in bones) {
          final bone = item as Map<String, dynamic>;
          final id = bone['id'] as String;
          _baseLayers[id] = (bone['z_index'] as num).toInt();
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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Match the exact portrait viewport used by character
                    // selection (260:760). The editor must show that same
                    // complete character, not stretch the rig across a wide
                    // canvas where the body becomes visually unreadable.
                    final previewHeight = math
                        .min(
                          constraints.maxHeight,
                          constraints.maxWidth * 760 / 260,
                        )
                        .toDouble();
                    final previewWidth = previewHeight * 260 / 760;
                    return Container(
                      key: const Key('c01-rig-editor-stage'),
                      width: double.infinity,
                      color: const Color(0xFF14221D),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(0, 0.28),
                                radius: 0.82,
                                colors: [Color(0xFF354D3C), Color(0xFF14221D)],
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 22),
                              child: Container(
                                width: previewWidth * 0.9,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: const Color(0x99070E0B),
                                  borderRadius: const BorderRadius.all(
                                    Radius.elliptical(180, 22),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x66000000),
                                      blurRadius: 28,
                                      spreadRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: InteractiveViewer(
                              panEnabled: true,
                              scaleEnabled: true,
                              minScale: 0.5,
                              maxScale: 4,
                              boundaryMargin: const EdgeInsets.all(240),
                              child: SizedBox(
                                key: const Key('c01-rig-editor-preview'),
                                width: previewWidth,
                                height: previewHeight,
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
                                    editorSelectedBone: _selectedBone,
                                    onEditorSelect: _selectBone,
                                    onEditorDrag: (id, delta) {
                                      setState(() {
                                        _selectedBone = id;
                                        _offsets[id] =
                                            (_offsets[id] ?? Offset.zero) +
                                            delta;
                                        _angleController.text =
                                            (_angles[id] ?? 0).toStringAsFixed(
                                              1,
                                            );
                                        _layerController.text =
                                            (_layers[id] ??
                                                    _baseLayers[id] ??
                                                    0)
                                                .toString();
                                        _offsetXController.text =
                                            (_offsets[id]?.dx ?? 0)
                                                .toStringAsFixed(1);
                                        _offsetYController.text =
                                            (_offsets[id]?.dy ?? 0)
                                                .toStringAsFixed(1);
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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
                      width: 70,
                      child: TextField(
                        controller: _offsetXController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(labelText: 'X px'),
                        onChanged: _setOffsetX,
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: TextField(
                        controller: _offsetYController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Y px'),
                        onChanged: _setOffsetY,
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _angleController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Winkel °',
                        ),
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
                      onPressed: () => _importFromClipboard(rig),
                      child: const Text('JSON EINFÜGEN'),
                    ),
                    ElevatedButton(
                      onPressed: _resetSelected,
                      child: const Text('TEIL ZURÜCKSETZEN'),
                    ),
                    ElevatedButton(
                      onPressed: _resetAll,
                      child: const Text('ALLES ZURÜCKSETZEN'),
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
