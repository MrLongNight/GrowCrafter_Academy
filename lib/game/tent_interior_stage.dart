import 'dart:async';

import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_visual_params.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/game/equipment_frames_catalog.dart';
import 'package:growcrafter_academy/game/plant_3d_tent_overlay.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive two-step bedroom and tent stage with a procedural comic fallback.
class TentInteriorStage extends StatefulWidget {
  const TentInteriorStage({
    required this.onZoneSelected,
    this.onOpenTent,
    this.onCloseTent,
    this.plantCount = 0,
    this.plantVisuals = const [],
    this.demoPlantPreview = false,
    this.characterAppearance,
    this.equipmentProductIds = const {},
    this.equipmentMappingsBySlot = const {},
    this.slotDependencies = const {},
    this.equipmentFrames = EquipmentFramesCatalog.empty,
    this.equipmentFrameVariantsBySlot = const {},
    this.onZoneInteraction,
    super.key,
  });
  final ValueChanged<TentZone> onZoneSelected;
  final VoidCallback? onOpenTent;
  final VoidCallback? onCloseTent;
  final int plantCount;

  /// Continuous visual parameters driving the 3D timelapse plant overlay and
  /// 2D shop-pot moisture frames inside the open tent.
  final List<PlantVisualParams> plantVisuals;

  /// When `true` and [plantVisuals] is empty, shows a demo 3D plant inside the
  /// open tent so it can be inspected without planting first.
  final bool demoPlantPreview;

  /// Optional appearance profile for the 3D character in the bedroom view.
  final CharacterAppearanceProfile? characterAppearance;

  /// Product IDs currently installed in each equipment slot.
  final Map<String, String> equipmentProductIds;

  /// Catalog-backed mapping for each installed equipment slot, when loaded.
  final Map<String, EquipmentMappingEntry> equipmentMappingsBySlot;

  /// Required installed slots for each dependent equipment slot.
  final Map<String, List<String>> slotDependencies;

  /// Indexed product frames; missing entries retain the neutral fallback.
  final EquipmentFramesCatalog equipmentFrames;

  /// Optional per-slot state override; the tent shell defaults off/open-active.
  final Map<String, EquipmentFrameVariant> equipmentFrameVariantsBySlot;

  /// Runs the shared walk-to-action controller when supplied.
  final Future<void> Function(TentZone zone)? onZoneInteraction;

  @override
  State<TentInteriorStage> createState() => _TentInteriorStageState();
}

enum TentZone { ceiling, lamp, poleWall, floorPots, floorUtility }

class _TentInteriorStageState extends State<TentInteriorStage> {
  bool _isOpen = false;
  bool _approaching = false;

  void _openTent() {
    if (_approaching) return;
    setState(() => _approaching = true);
  }

  void _closeTent() {
    setState(() => _isOpen = false);
    widget.onCloseTent?.call();
  }

  void _finishApproach() {
    if (!_approaching) return;
    setState(() {
      _approaching = false;
      _isOpen = true;
    });
    widget.onOpenTent?.call();
  }

  @override
  Widget build(BuildContext context) {
    final seenProductIds = <String>{};
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF2D9B3),
          border: Border.all(color: const Color(0xFF3B2A20), width: 4),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _isOpen
                    ? 'game_assets/runtime/scenes/S04_schlafzimmer_growzelt/'
                          'l1_base/tent_interior_cleanplate_full.webp'
                    : 'game_assets/runtime/scenes/S04_schlafzimmer_growzelt/'
                          'l1_base/cleanplate_full.webp',
                key: ValueKey<String>(
                  _isOpen ? 's04-tent-interior-bg' : 's04-bedroom-bg',
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    CustomPaint(painter: _TentRoomPainter(isOpen: _isOpen)),
              ),
            ),
            _tentShellImage(),
            if (_isOpen &&
                widget.equipmentProductIds['tent'] != null &&
                _tentShellFrameAsset() == null)
              Positioned(
                left: 12,
                bottom: 8,
                child: Text(
                  _equipmentLabelForProduct(
                    widget.equipmentProductIds['tent']!,
                  ),
                  key: Key(
                    'tent-asset-slot-${widget.equipmentProductIds['tent']}',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF3B2A20),
                    fontSize: 11,
                  ),
                ),
              ),
            if (!_isOpen) ...[
              if (_tentShellFrameAsset() == null) ...[
                Positioned(
                  left: 18,
                  bottom: 22,
                  width: 240,
                  height: 170,
                  child: IgnorePointer(
                    child: Image.asset(
                      'game_assets/runtime/scenes/S04_schlafzimmer_growzelt/'
                      'l2_dynamic/bed_variants_01_trans.webp',
                      key: const Key('s04-bedroom-bed'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                Positioned(
                  right: 54,
                  bottom: 18,
                  width: 230,
                  height: 270,
                  child: GestureDetector(
                    onTap: _approaching ? null : _openTent,
                    child: Image.asset(
                      'game_assets/runtime/scenes/S04_schlafzimmer_growzelt/'
                      'l2_dynamic/growtent_outside_seq_trans_f01.webp',
                      key: const Key('s04-bedroom-tent-outside'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
              Align(
                alignment: const Alignment(0.18, 0.86),
                child: Semantics(
                  button: true,
                  label: 'Zum Growzelt gehen',
                  child: FilledButton.icon(
                    key: const Key('tent-open'),
                    onPressed: _approaching ? null : _openTent,
                    icon: const Icon(Icons.directions_walk),
                    label: Text(
                      _approaching ? 'Zum Zelt gehen …' : 'Zum Zelt gehen',
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedAlign(
                    alignment: _approaching
                        ? const Alignment(0.12, 0.85)
                        : const Alignment(-0.78, 0.90),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeInOut,
                    onEnd: _finishApproach,
                    child: SizedBox(
                      key: const Key('s04-bedroom-3d-character'),
                      width: 68,
                      height: 150,
                      child: Modular3DCharacterSprite(
                        appearance:
                            widget.characterAppearance ??
                            const CharacterAppearanceProfile(),
                        animationActionId: _approaching ? 'walk' : 'idle',
                        yawDegrees: _approaching ? 45 : 15,
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              if (widget.plantVisuals.isNotEmpty || widget.demoPlantPreview)
                Positioned.fill(
                  child: Plant3DTentOverlay(
                    plants: widget.plantVisuals.isNotEmpty
                        ? widget.plantVisuals
                        : <PlantVisualParams>[
                            Plant3DTentOverlay.demoPreviewPlantVisuals(),
                          ],
                  ),
                ),
              _zoneButton(
                TentZone.ceiling,
                'Abluft',
                const Alignment(-0.72, -0.82),
                seenProductIds,
              ),
              _zoneButton(
                TentZone.lamp,
                'Lampe',
                const Alignment(0.72, -0.82),
                seenProductIds,
              ),
              _zoneButton(
                TentZone.poleWall,
                'Sensoren & Lüfter',
                const Alignment(-0.84, 0.05),
                seenProductIds,
              ),
              _zoneButton(
                TentZone.floorPots,
                'Pflanzen (${widget.plantCount}/3)',
                const Alignment(0, 0.88),
                seenProductIds,
              ),
              _zoneButton(
                TentZone.floorUtility,
                'Werkzeuge',
                const Alignment(0.84, 0.05),
                seenProductIds,
              ),
              Positioned(
                left: 12,
                bottom: 12,
                child: IconButton.filledTonal(
                  key: const Key('tent-close'),
                  tooltip: 'Zelt schließen',
                  onPressed: _closeTent,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<String> _productIdsForZone(TentZone zone, Set<String> seenProductIds) {
    final slots = switch (zone) {
      TentZone.ceiling => const ['exhaust', 'carbon_filter'],
      TentZone.lamp => const ['lamp'],
      TentZone.poleWall => const ['measurement', 'circulation', 'security'],
      TentZone.floorPots =>
        widget.equipmentProductIds.keys
            .where((key) => key.startsWith('pot_'))
            .toList(),
      TentZone.floorUtility => const ['timer', 'utility'],
    };
    final productIds = <String>[];
    for (final slot in slots) {
      final requiredSlots = widget.slotDependencies[slot] ?? const <String>[];
      if (requiredSlots.any(
        (required) => !widget.equipmentProductIds.containsKey(required),
      )) {
        continue;
      }
      final productId = widget.equipmentProductIds[slot];
      // Multi-slot bundles (e.g. vent_t1_01) share one sprite and key.
      if (productId != null && seenProductIds.add(productId)) {
        productIds.add(productId);
      }
    }
    return productIds;
  }

  EquipmentFrameAsset? _tentShellFrameAsset() {
    final productId = widget.equipmentProductIds['tent'];
    if (productId == null) return null;
    final mapping = widget.equipmentMappingsBySlot['tent'];
    if (mapping != null && !mapping.isEquipable) return null;
    final variant =
        widget.equipmentFrameVariantsBySlot['tent'] ??
        (_isOpen
            ? EquipmentFrameVariant.tentActive
            : EquipmentFrameVariant.tentOff);
    return widget.equipmentFrames.frameFor(productId, variant);
  }

  Widget _tentShellImage() {
    final frame = _tentShellFrameAsset();
    if (frame == null) return const SizedBox.shrink();
    final variant =
        widget.equipmentFrameVariantsBySlot['tent'] ??
        (_isOpen
            ? EquipmentFrameVariant.tentActive
            : EquipmentFrameVariant.tentOff);
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.center,
          child: FractionallySizedBox(
            widthFactor: 0.46,
            heightFactor: 0.9,
            child: Image.asset(
              frame.assetPath,
              key: Key('tent-shell-frame-${variant.name}'),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  EquipmentFrameVariant _variantForSlot(String? slot) {
    final explicit = widget.equipmentFrameVariantsBySlot[slot];
    if (explicit != null) return explicit;
    if (slot != null && slot.startsWith('pot_')) {
      final potIndex = int.tryParse(slot.substring(4));
      if (potIndex != null &&
          potIndex >= 0 &&
          potIndex < widget.plantVisuals.length) {
        return switch (widget.plantVisuals[potIndex].potMoistureState) {
          PotMoistureVisualState.dry => EquipmentFrameVariant.tentOff,
          PotMoistureVisualState.normal => EquipmentFrameVariant.tentActive,
          PotMoistureVisualState.wet => EquipmentFrameVariant.tentAlt,
        };
      }
    }
    return EquipmentFrameVariant.tentActive;
  }

  EquipmentFrameAsset? _equipmentFrameForProduct(String productId) {
    String? slot;
    for (final entry in widget.equipmentProductIds.entries) {
      if (entry.value == productId) {
        slot = entry.key;
        break;
      }
    }
    if (slot == null) return null;
    final mapping = widget.equipmentMappingsBySlot[slot];
    if (mapping != null && !mapping.isEquipable) return null;
    final variant = _variantForSlot(slot);
    return widget.equipmentFrames.frameFor(productId, variant);
  }

  Widget _equipmentVisual(String productId) {
    final frame = _equipmentFrameForProduct(productId);
    if (frame == null) {
      return Text(
        _equipmentLabelForProduct(productId),
        key: Key('tent-asset-slot-$productId'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10),
      );
    }
    String? slot;
    for (final entry in widget.equipmentProductIds.entries) {
      if (entry.value == productId) {
        slot = entry.key;
        break;
      }
    }
    final variant = _variantForSlot(slot);
    return Image.asset(
      frame.assetPath,
      key: Key('tent-equipment-frame-$productId-${variant.name}'),
      width: 72,
      height: 46,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Text(
        _equipmentLabelForProduct(productId),
        key: Key('tent-asset-slot-$productId'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10),
      ),
    );
  }

  String _equipmentLabelForProduct(String productId) {
    EquipmentMappingEntry? entry;
    for (final mapping in widget.equipmentMappingsBySlot.values) {
      if (mapping.productId == productId) {
        entry = mapping;
        break;
      }
    }
    return _labelForMapping(entry, productId);
  }

  String _labelForMapping(EquipmentMappingEntry? mapping, String productId) {
    if (mapping == null) return 'Produkt: $productId · Visual folgt';
    return switch (mapping.visualizationStatus) {
      EquipmentVisualizationStatus.assetReady => 'Asset bereit: $productId',
      EquipmentVisualizationStatus.assetPending => 'Visual folgt: $productId',
      EquipmentVisualizationStatus.inventoryOnly => 'Inventar: $productId',
    };
  }

  Widget _zoneButton(
    TentZone zone,
    String label,
    Alignment alignment,
    Set<String> seenProductIds,
  ) {
    final productIds = _productIdsForZone(zone, seenProductIds);
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FilledButton.tonal(
          key: Key('tent-zone-${zone.name}'),
          onPressed: () {
            final interaction = widget.onZoneInteraction;
            if (interaction != null) {
              unawaited(interaction(zone));
            } else {
              widget.onZoneSelected(zone);
            }
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xDD172520),
            side: const BorderSide(color: Color(0xAA8BC34A), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, textAlign: TextAlign.center),
              for (final productId in productIds) _equipmentVisual(productId),
            ],
          ),
        ),
      ),
    );
  }
}

class _TentRoomPainter extends CustomPainter {
  const _TentRoomPainter({required this.isOpen});
  final bool isOpen;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = const Color(0xFF3B2A20);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE7C69D),
    );
    final room = Rect.fromLTWH(
      size.width * .08,
      size.height * .08,
      size.width * .84,
      size.height * .84,
    );
    canvas.drawRect(room, Paint()..color = const Color(0xFF202A27));
    final interior = Rect.fromLTWH(
      size.width * .12,
      size.height * .12,
      size.width * .76,
      size.height * .76,
    );
    canvas.drawRect(interior, Paint()..color = const Color(0xFF30483D));
    canvas.drawRect(
      Rect.fromLTWH(
        interior.left,
        interior.top,
        interior.width,
        interior.height * .13,
      ),
      Paint()..color = const Color(0xFF263A32),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        interior.left,
        interior.bottom - interior.height * .18,
        interior.width,
        interior.height * .18,
      ),
      Paint()..color = const Color(0xFF71553D),
    );
    final seamPaint = Paint()
      ..color = const Color(0xFF17251F)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(interior.left, interior.top),
      Offset(interior.left, interior.bottom),
      seamPaint,
    );
    canvas.drawLine(
      Offset(interior.right, interior.top),
      Offset(interior.right, interior.bottom),
      seamPaint,
    );
    if (isOpen) {
      // Dynamic lamp suspension and equipment cabling are drawn by the stage,
      // never baked into the product sprites.
      canvas.drawLine(
        Offset(size.width * .35, size.height * .25),
        Offset(size.width * .35, size.height * .35),
        Paint()
          ..color = const Color(0xFF70777B)
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        Offset(size.width * .65, size.height * .25),
        Offset(size.width * .65, size.height * .35),
        Paint()
          ..color = const Color(0xFF70777B)
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        Offset(size.width * .35, size.height * .35),
        Offset(size.width * .65, size.height * .35),
        ink..strokeWidth = 4,
      );
      final cable = Paint()
        ..color = const Color(0xFF3B2A20)
        ..strokeWidth = 2;
      canvas.drawPath(
        Path()
          ..moveTo(size.width * .84, size.height * .46)
          ..lineTo(size.width * .9, size.height * .46)
          ..lineTo(size.width * .9, size.height * .88),
        cable,
      );
      for (final y in [.18, .24]) {
        canvas.drawLine(
          Offset(size.width * .14, size.height * y),
          Offset(size.width * .86, size.height * y),
          ink..strokeWidth = 5,
        );
      }
      canvas.drawLine(
        Offset(size.width * .14, size.height * .5),
        Offset(size.width * .86, size.height * .5),
        ink..strokeWidth = 3,
      );
      for (var i = 0; i < 3; i++) {
        final x = size.width * (.3 + i * .2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 18, size.height * .69, 36, size.height * .16),
            const Radius.circular(7),
          ),
          Paint()..color = const Color(0xFFB67B4B),
        );
        canvas.drawLine(
          Offset(x, size.height * .69),
          Offset(x, size.height * .53),
          Paint()
            ..color = const Color(0xFF3E7F3A)
            ..strokeWidth = 4,
        );
        canvas.drawCircle(
          Offset(x - 10, size.height * .57),
          8,
          Paint()..color = const Color(0xFF5FAE4B),
        );
        canvas.drawCircle(
          Offset(x + 10, size.height * .59),
          8,
          Paint()..color = const Color(0xFF5FAE4B),
        );
      }
    } else {
      final doorShade = Paint()..color = const Color(0x33202A27);
      canvas.drawRect(
        Rect.fromLTWH(
          interior.left + interior.width * .04,
          interior.top + interior.height * .04,
          interior.width * .92,
          interior.height * .92,
        ),
        doorShade,
      );
      canvas.drawLine(
        Offset(size.width * .5, size.height * .1),
        Offset(size.width * .5, size.height * .91),
        ink..strokeWidth = 3,
      );
      canvas.drawCircle(
        Offset(size.width * .5, size.height * .52),
        5,
        Paint()..color = const Color(0xFFE7C69D),
      );
      canvas.drawLine(
        Offset(size.width * .16, size.height * .78),
        Offset(size.width * .84, size.height * .78),
        Paint()
          ..color = const Color(0x557A9B82)
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TentRoomPainter oldDelegate) =>
      oldDelegate.isOpen != isOpen;
}
