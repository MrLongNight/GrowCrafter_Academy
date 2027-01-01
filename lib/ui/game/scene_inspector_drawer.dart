import 'package:flutter/services.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:material_ui/material_ui.dart';

/// Collapsible edge-mounted QA drawer (`WORLD-11`) for inspecting scene
/// variants, anchor/bounds overlays, and live slot coordinates.
///
/// Renders only when [enabled] is `true` (defaults to
/// [kSceneInspectorAvailable]).
class SceneInspectorDrawer extends StatefulWidget {
  /// Creates a collapsible Scene Inspector Drawer.
  const SceneInspectorDrawer({
    required this.controller,
    this.enabled,
    this.showNpcControls = false,
    this.showDoorControl = true,
    super.key,
  });

  /// Controller owning inspector state and live overrides.
  final SceneInspectorController controller;

  /// Explicit visibility override; defaults to [kSceneInspectorAvailable].
  final bool? enabled;

  /// Shows S01 shopkeeper / cat / tent / disco controls when `true`.
  final bool showNpcControls;

  /// Shows the door / airlock open toggle when `true`.
  final bool showDoorControl;

  @override
  State<SceneInspectorDrawer> createState() => _SceneInspectorDrawerState();
}

class _SceneInspectorDrawerState extends State<SceneInspectorDrawer> {
  String? _copiedStatus;
  double _dpadStepPx = 1;

  Future<void> _copyJson({required bool allModified}) async {
    final payload = widget.controller.exportLayoutJson(
      includeAllModified: allModified,
    );
    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    setState(() {
      _copiedStatus = allModified ? 'JSON (Alle) kopiert' : 'Slot-JSON kopiert';
    });
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _copiedStatus = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.enabled ?? kSceneInspectorAvailable;
    if (!isEnabled) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final isOpen = ctrl.isOpen;
        return Positioned(
          right: 0,
          top: 8,
          bottom: 8,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Narrow edge handle tab to expand/collapse without blocking scene.
              Material(
                color: const Color(0xDD14201C),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(10),
                ),
                elevation: 4,
                child: InkWell(
                  key: const Key('scene-inspector-handle'),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(10),
                  ),
                  onTap: ctrl.toggleOpen,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 14,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOpen ? Icons.chevron_right : Icons.tune,
                          color: Colors.lightGreenAccent,
                          size: 18,
                        ),
                        const SizedBox(height: 4),
                        // l10n-ignore: Dev-only Scene Inspector QA handle label
                        const Text(
                          'QA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isOpen) _buildPanel(context, ctrl),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPanel(BuildContext context, SceneInspectorController ctrl) {
    final slot = ctrl.selectedSlot;
    final effective = slot == null ? null : ctrl.effectiveSlot(slot);
    final tweak = slot == null ? null : ctrl.tweakFor(slot.slotId);
    final activeRef = slot == null ? null : ctrl.overrideReferenceFor(slot);
    final weatherLabel = switch (ctrl.weatherIndex) {
      1 => 'Regen',
      2 => 'Schnee',
      _ => 'Klar',
    };
    final hourLabel = ctrl.hourOverride == null
        ? 'Live'
        : '${ctrl.hourOverride}:00';

    return Material(
      key: const Key('scene-inspector-panel'),
      color: const Color(0xEE101815),
      elevation: 8,
      child: SizedBox(
        width: 268,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    // l10n-ignore: Dev-only Scene Inspector header with scene ID
                    child: Text(
                      'Inspector · ${ctrl.sceneId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.lightGreenAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('scene-inspector-reset-all'),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Reset all',
                    icon: const Icon(
                      Icons.restart_alt,
                      size: 16,
                      color: Colors.white70,
                    ),
                    onPressed: ctrl.resetAll,
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 10),
              // Overlay + Auto-Carousel quick toggles
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _ToggleChip(
                    key: const Key('scene-inspector-bounds-toggle'),
                    label: 'Box/Anker',
                    active: ctrl.showBoundsOverlay,
                    onTap: ctrl.toggleBoundsOverlay,
                  ),
                  _ToggleChip(
                    key: const Key('scene-inspector-carousel-toggle'),
                    label: ctrl.autoCarousel ? 'Karussell ■' : 'Karussell ▶',
                    active: ctrl.autoCarousel,
                    onTap: ctrl.toggleCarousel,
                  ),
                  if (widget.showDoorControl)
                    _ToggleChip(
                      key: const Key('scene-inspector-door-toggle'),
                      label: ctrl.forceDoorOpen ? 'Tür: AUF' : 'Tür: ZU',
                      active: ctrl.forceDoorOpen,
                      onTap: ctrl.toggleDoorOpen,
                    ),
                  if (widget.showNpcControls)
                    _ToggleChip(
                      key: const Key('scene-inspector-disco-toggle'),
                      label: 'Disco',
                      active: ctrl.discoModeOverride,
                      onTap: ctrl.toggleDiscoMode,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // Global scene state steppers
              _StepperRow(
                label: 'Zeit',
                value: hourLabel,
                prevKey: const Key('scene-inspector-hour-prev'),
                nextKey: const Key('scene-inspector-hour-next'),
                onPrev: () => ctrl.stepHour(-1),
                onNext: () => ctrl.stepHour(1),
              ),
              _StepperRow(
                label: 'Wetter',
                value: weatherLabel,
                prevKey: const Key('scene-inspector-weather-prev'),
                nextKey: const Key('scene-inspector-weather-next'),
                onPrev: () => ctrl.stepWeather(-1),
                onNext: () => ctrl.stepWeather(1),
              ),
              if (ctrl.slots.isNotEmpty)
                _StepperRow(
                  label: 'Seed',
                  value: '${ctrl.seedOverride ?? "Auto"}',
                  prevKey: const Key('scene-inspector-seed-prev'),
                  nextKey: const Key('scene-inspector-seed-next'),
                  onPrev: () => ctrl.stepSeed(-1),
                  onNext: () => ctrl.stepSeed(1),
                ),
              if (widget.showNpcControls) ...[
                _StepperRow(
                  label: 'Verkäufer',
                  value: ctrl.shopkeeperModeIndex == null
                      ? 'Auto'
                      : '#${ctrl.shopkeeperModeIndex}',
                  prevKey: const Key('scene-inspector-shopkeeper-prev'),
                  nextKey: const Key('scene-inspector-shopkeeper-next'),
                  onPrev: () => ctrl.stepShopkeeperMode(-1),
                  onNext: () => ctrl.stepShopkeeperMode(1),
                ),
                _StepperRow(
                  label: 'Katze',
                  value: ctrl.catModeIndex == null
                      ? 'Auto'
                      : '#${ctrl.catModeIndex}',
                  prevKey: const Key('scene-inspector-cat-prev'),
                  nextKey: const Key('scene-inspector-cat-next'),
                  onPrev: () => ctrl.stepCatMode(-1),
                  onNext: () => ctrl.stepCatMode(1),
                ),
                _StepperRow(
                  label: 'Demo-Zelt',
                  value: switch (ctrl.tentOpenOverride) {
                    null => 'Auto',
                    true => 'Offen',
                    false => 'Zu',
                  },
                  prevKey: const Key('scene-inspector-tent-prev'),
                  nextKey: const Key('scene-inspector-tent-next'),
                  onPrev: ctrl.stepTentOpen,
                  onNext: ctrl.stepTentOpen,
                ),
              ],
              if (slot != null && effective != null && tweak != null) ...[
                const Divider(color: Colors.white24, height: 14),
                _StepperRow(
                  label: 'Slot',
                  value: slot.slotId,
                  prevKey: const Key('scene-inspector-slot-prev'),
                  nextKey: const Key('scene-inspector-slot-next'),
                  onPrev: () => ctrl.stepSelectedSlot(-1),
                  onNext: () => ctrl.stepSelectedSlot(1),
                ),
                if (slot.pool.isNotEmpty)
                  _StepperRow(
                    label: 'Variante',
                    value:
                        '${(tweak.poolIndex ?? 0) + 1}/${slot.pool.length} '
                        '${(activeRef ?? slot.pool.first).split(':').last}',
                    prevKey: const Key('scene-inspector-variant-prev'),
                    nextKey: const Key('scene-inspector-variant-next'),
                    onPrev: () => ctrl.stepSelectedVariant(-1),
                    onNext: () => ctrl.stepSelectedVariant(1),
                  ),
                const SizedBox(height: 4),
                // l10n-ignore: Dev-only live coordinates readout
                Text(
                  'x=${effective.x.toStringAsFixed(1)}  '
                  'y=${effective.y.toStringAsFixed(1)}  '
                  's=${effective.scale.toStringAsFixed(2)}  (${effective.anchor})',
                  key: const Key('scene-inspector-slot-coords'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 6),
                _DpadControls(
                  stepPx: _dpadStepPx,
                  onStepChanged: (step) => setState(() => _dpadStepPx = step),
                  onNudge: (dx, dy) => ctrl.nudgeSelected(dx: dx, dy: dy),
                ),
                const SizedBox(height: 6),
                _NudgeRow(
                  label: 'X',
                  keys: const [
                    Key('scene-inspector-x-m5'),
                    Key('scene-inspector-x-m1'),
                    Key('scene-inspector-x-p1'),
                    Key('scene-inspector-x-p5'),
                  ],
                  labels: const ['-5', '-1', '+1', '+5'],
                  onTap: [
                    () => ctrl.nudgeSelected(dx: -5),
                    () => ctrl.nudgeSelected(dx: -1),
                    () => ctrl.nudgeSelected(dx: 1),
                    () => ctrl.nudgeSelected(dx: 5),
                  ],
                ),
                _NudgeRow(
                  label: 'Y',
                  keys: const [
                    Key('scene-inspector-y-m5'),
                    Key('scene-inspector-y-m1'),
                    Key('scene-inspector-y-p1'),
                    Key('scene-inspector-y-p5'),
                  ],
                  labels: const ['-5', '-1', '+1', '+5'],
                  onTap: [
                    () => ctrl.nudgeSelected(dy: -5),
                    () => ctrl.nudgeSelected(dy: -1),
                    () => ctrl.nudgeSelected(dy: 1),
                    () => ctrl.nudgeSelected(dy: 5),
                  ],
                ),
                _NudgeRow(
                  label: 'Scale',
                  keys: const [
                    Key('scene-inspector-s-m05'),
                    Key('scene-inspector-s-m01'),
                    Key('scene-inspector-s-p01'),
                    Key('scene-inspector-s-p05'),
                  ],
                  labels: const ['-.05', '-.01', '+.01', '+.05'],
                  onTap: [
                    () => ctrl.nudgeSelected(dScale: -0.05),
                    () => ctrl.nudgeSelected(dScale: -0.01),
                    () => ctrl.nudgeSelected(dScale: 0.01),
                    () => ctrl.nudgeSelected(dScale: 0.05),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('scene-inspector-copy-slot'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          foregroundColor: Colors.lightGreenAccent,
                          side: const BorderSide(
                            color: Colors.lightGreenAccent,
                          ),
                        ),
                        onPressed: () => _copyJson(allModified: false),
                        // l10n-ignore: Dev-only copy slot JSON button
                        child: const Text(
                          'Slot JSON',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('scene-inspector-copy-all'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          foregroundColor: Colors.lightGreenAccent,
                          side: const BorderSide(
                            color: Colors.lightGreenAccent,
                          ),
                        ),
                        onPressed: () => _copyJson(allModified: true),
                        // l10n-ignore: Dev-only copy all modified JSON button
                        child: const Text(
                          'Alle JSON',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      key: const Key('scene-inspector-reset-slot'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white30),
                      ),
                      onPressed: ctrl.resetSelectedSlot,
                      // l10n-ignore: Dev-only slot reset button
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                if (_copiedStatus != null) ...[
                  const SizedBox(height: 4),
                  // l10n-ignore: Dev-only clipboard confirmation
                  Text(
                    _copiedStatus!,
                    key: const Key('scene-inspector-copied-badge'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.lightGreenAccent,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Visual selection outline (white for the active asset), optional green bounds
/// box, red anchor dot, coordinate badge, one-finger drag, and two-finger
/// pinch-scale gestures for a slot.
class SceneSlotBoundsOverlay extends StatefulWidget {
  /// Wraps [child] with selection outline, optional debug box, and touch
  /// gestures.
  const SceneSlotBoundsOverlay({
    required this.slot,
    required this.isSelected,
    required this.child,
    this.anchorAlignment = Alignment.bottomCenter,
    this.showDetails = true,
    this.onTapSelect,
    this.onDragDelta,
    this.onScaleFactor,
    super.key,
  });

  /// Effective slot (including live inspector tweaks).
  final SceneLayoutSlot slot;

  /// Highlights this slot with a crisp white outline and enables dragging.
  final bool isSelected;

  /// When `true`, also renders non-selected boxes, anchor dot and badge.
  final bool showDetails;

  /// Normalized anchor alignment inside the sprite box.
  final Alignment anchorAlignment;

  /// Optional tap handler to select this slot in the drawer.
  final VoidCallback? onTapSelect;

  /// Optional single-finger drag handler receiving screen-space deltas.
  final ValueChanged<Offset>? onDragDelta;

  /// Optional two-finger pinch handler receiving incremental scale factors.
  final ValueChanged<double>? onScaleFactor;

  /// Underlying sprite widget.
  final Widget child;

  @override
  State<SceneSlotBoundsOverlay> createState() => _SceneSlotBoundsOverlayState();
}

class _SceneSlotBoundsOverlayState extends State<SceneSlotBoundsOverlay> {
  double _lastScale = 1;

  void _handleScaleStart(ScaleStartDetails details) {
    _lastScale = 1;
    if (!widget.isSelected) {
      widget.onTapSelect?.call();
    }
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (!widget.isSelected) return;
    if (details.pointerCount >= 2 && widget.onScaleFactor != null) {
      final deltaFactor = details.scale / _lastScale;
      _lastScale = details.scale;
      if (deltaFactor.isFinite &&
          deltaFactor > 0 &&
          (deltaFactor - 1).abs() > 0.002) {
        widget.onScaleFactor!(deltaFactor);
      }
      return;
    }
    if (widget.onDragDelta != null && details.focalPointDelta != Offset.zero) {
      widget.onDragDelta!(details.focalPointDelta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final isSelected = widget.isSelected;
    final showDetails = widget.showDetails;
    final borderColor = isSelected ? Colors.white : Colors.lightGreenAccent;
    final showBorder = isSelected || showDetails;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTapSelect,
      onScaleStart: widget.onDragDelta != null || widget.onScaleFactor != null
          ? _handleScaleStart
          : null,
      onScaleUpdate: widget.onDragDelta != null || widget.onScaleFactor != null
          ? _handleScaleUpdate
          : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (showBorder)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  key: isSelected
                      ? Key('scene-inspector-outline-${slot.slotId}')
                      : null,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: borderColor,
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(0xAA000000),
                              blurRadius: 3,
                              spreadRadius: 0.5,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          if (showDetails) ...[
            // Red anchor dot at the authored anchor alignment.
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: widget.anchorAlignment,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            // Compact slot_id + coordinates badge.
            Positioned(
              left: 0,
              top: -14,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  color: const Color(0xCC000000),
                  // l10n-ignore: Dev-only sprite overlay coordinate label
                  child: Text(
                    '${slot.slotId} (${slot.x.toStringAsFixed(0)},${slot.y.toStringAsFixed(0)} s${slot.scale.toStringAsFixed(2)})',
                    style: TextStyle(
                      color: borderColor,
                      fontSize: 8.5,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DpadControls extends StatelessWidget {
  const _DpadControls({
    required this.stepPx,
    required this.onStepChanged,
    required this.onNudge,
  });

  final double stepPx;
  final ValueChanged<double> onStepChanged;
  final void Function(double dx, double dy) onNudge;

  @override
  Widget build(BuildContext context) {
    Widget dirButton(Key key, IconData icon, double dx, double dy) => InkWell(
      key: key,
      onTap: () => onNudge(dx, dy),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30),
        ),
        child: Icon(icon, size: 24, color: Colors.white),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // l10n-ignore: Dev-only D-pad step size label
              const Text(
                'Schritt',
                style: TextStyle(color: Colors.white70, fontSize: 10.5),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final s in const [1.0, 5.0, 20.0])
                    InkWell(
                      key: Key('scene-inspector-dpad-step-${s.toInt()}'),
                      onTap: () => onStepChanged(s),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: stepPx == s
                              ? Colors.lightGreenAccent.withValues(alpha: 0.25)
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: stepPx == s
                                ? Colors.lightGreenAccent
                                : Colors.white24,
                          ),
                        ),
                        // l10n-ignore: Dev-only pixel step button
                        child: Text(
                          '${s.toInt()}px',
                          style: TextStyle(
                            color: stepPx == s
                                ? Colors.lightGreenAccent
                                : Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            dirButton(
              const Key('scene-inspector-dpad-up'),
              Icons.keyboard_arrow_up,
              0,
              -stepPx,
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                dirButton(
                  const Key('scene-inspector-dpad-left'),
                  Icons.keyboard_arrow_left,
                  -stepPx,
                  0,
                ),
                const SizedBox(width: 10),
                dirButton(
                  const Key('scene-inspector-dpad-right'),
                  Icons.keyboard_arrow_right,
                  stepPx,
                  0,
                ),
              ],
            ),
            const SizedBox(height: 3),
            dirButton(
              const Key('scene-inspector-dpad-down'),
              Icons.keyboard_arrow_down,
              0,
              stepPx,
            ),
          ],
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.active,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: active ? Colors.lightGreenAccent : Colors.white10,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.black : Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.prevKey,
    required this.nextKey,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final String value;
  final Key prevKey;
  final Key nextKey;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ),
        _SmallBtn(key: prevKey, label: '<', onTap: onPrev),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _SmallBtn(key: nextKey, label: '>', onTap: onNext),
      ],
    ),
  );
}

class _NudgeRow extends StatelessWidget {
  const _NudgeRow({
    required this.label,
    required this.keys,
    required this.labels,
    required this.onTap,
  });

  final String label;
  final List<Key> keys;
  final List<String> labels;
  final List<VoidCallback> onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ),
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _SmallBtn(key: keys[i], label: labels[i], onTap: onTap[i]),
            ),
          ),
        ],
      ],
    ),
  );
}

class _SmallBtn extends StatelessWidget {
  const _SmallBtn({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
