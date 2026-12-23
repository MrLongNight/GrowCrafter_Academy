import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'c01_animation.dart';
import 'c01_rig_geometry.dart';

/// Data-driven renderer for the calibrated C01 v3.0.0 rig package.
///
/// Geometry, pivots, sprite sizes, and draw order are read from the imported
/// manifest/rig data. The renderer never infers joints from image bounds.
class C01CharacterRigV3Widget extends StatefulWidget {
  const C01CharacterRigV3Widget({
    required this.phase,
    required this.idle,
    this.walking = false,
    this.actionPose,
    this.viewMode = 'three_quarter',
    this.editorMode = false,
    this.editorOffsets = const {},
    this.editorAngles = const {},
    this.editorLayers = const {},
    this.onEditorSelect,
    this.onEditorDrag,
    super.key,
  });

  final double phase;
  final bool idle;
  final bool walking;
  final C01Pose? actionPose;
  final String viewMode;
  final bool editorMode;
  final Map<String, Offset> editorOffsets;
  final Map<String, double> editorAngles;
  final Map<String, int> editorLayers;
  final ValueChanged<String>? onEditorSelect;
  final void Function(String, Offset)? onEditorDrag;

  @override
  State<C01CharacterRigV3Widget> createState() =>
      _C01CharacterRigV3WidgetState();
}

class _C01CharacterRigV3WidgetState extends State<C01CharacterRigV3Widget> {
  static const _rigPath =
      'game_assets/C01_character-male_import_package/'
      'C01_character-male_rig_calibrated.json';
  static const _spriteRoot =
      'game_assets/C01_character-male_import_package/sprites/';

  late final Future<Map<String, dynamic>> _config = rootBundle
      .loadString(_rigPath)
      .then((raw) => jsonDecode(raw) as Map<String, dynamic>);

  double _rad(double degrees) => degrees * math.pi / 180.0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _config,
      builder: (context, snapshot) {
        final config = snapshot.data;
        if (config == null) {
          if (snapshot.hasError) {
            return const SizedBox.shrink();
          }
          return const SizedBox.shrink();
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            if (!width.isFinite ||
                !height.isFinite ||
                width <= 0 ||
                height <= 0) {
              return const SizedBox.shrink();
            }
            return _buildRig(config, width, height);
          },
        );
      },
    );
  }

  Widget _buildRig(Map<String, dynamic> config, double width, double height) {
    final sprites = config['sprites'] as Map<String, dynamic>;
    final skeleton = config['skeleton'] as Map<String, dynamic>;
    final bonesJson = skeleton['bones_topological_order'] as List<dynamic>;
    final animationName = widget.walking ? 'walk' : 'idle';
    final animation =
        (config['animations'] as Map<String, dynamic>)[animationName]
            as Map<String, dynamic>;
    final pose = widget.actionPose;
    final angles = <String, double>{};
    final omega =
        (animation[widget.walking ? 'omega_rad_s' : 'torso_scale_y_omega']
                as num)
            .toDouble();
    final phase = widget.walking ? widget.phase : widget.phase * omega;
    final wave = math.sin(phase);

    if (widget.walking) {
      final thighAmp = (animation['thigh_amp_deg'] as num).toDouble();
      final shinMax = (animation['shin_bend_max_deg'] as num).toDouble();
      final shoeRatio = ((animation['shoe_counter_ratio'] ?? 0.85) as num)
          .toDouble();
      for (final side in ['front', 'back']) {
        final p = side == 'front' ? phase : phase + math.pi;
        final thighDeg = -thighAmp * math.sin(p);
        final shinDeg = shinMax * math.max(0.0, math.cos(p));
        angles['leg_${side}_thigh'] = _rad(thighDeg);
        angles['leg_${side}_shin'] = _rad(shinDeg);
        angles['leg_${side}_shoe'] = _rad(-(thighDeg + shinDeg) * shoeRatio);
      }
      final armAmp = (animation['arm_upper_amp_deg'] as num).toDouble();
      final forearmBase = (animation['arm_forearm_base_deg'] as num).toDouble();
      final forearmSwing = (animation['arm_forearm_swing_deg'] as num)
          .toDouble();
      for (final side in ['front', 'back']) {
        final p = side == 'front' ? phase : phase + math.pi;
        angles['arm_${side}_upper'] = _rad(armAmp * math.sin(p));
        angles['arm_${side}_forearm'] = _rad(
          forearmBase + forearmSwing * math.max(0.0, -math.sin(p)),
        );
      }
      angles['torso'] = _rad(((animation['torso_deg'] ?? 0) as num).toDouble());
      angles['head'] = _rad(((animation['head_deg'] ?? 0) as num).toDouble());
    } else {
      final armAmp = (animation['arm_upper_deg_amp'] as num).toDouble();
      angles['arm_front_upper'] = _rad(armAmp * wave);
      angles['arm_back_upper'] = _rad(-armAmp * wave);
      final forearm = _rad((animation['arm_forearm_deg'] as num).toDouble());
      angles['arm_front_forearm'] = forearm;
      angles['arm_back_forearm'] = forearm;
      angles['head'] = _rad(
        (animation['head_deg_amp'] as num).toDouble() * math.sin(phase * 0.7),
      );
    }

    if (pose != null) {
      angles['leg_front_thigh'] = pose.leftLeg;
      angles['leg_back_thigh'] = pose.rightLeg;
      angles['arm_front_upper'] = pose.leftArm;
      angles['arm_back_upper'] = pose.rightArm;
      angles['torso'] = pose.torsoLean;
      angles['head'] = pose.headTilt;
    }

    final viewModes = config['view_modes'] as Map<String, dynamic>;
    final view = viewModes[widget.viewMode] as Map<String, dynamic>;
    final visibleFace = view['show_face_parts'] as bool;
    final facePerspective = view['face_perspective_key'] as String?;
    final eyesId = facePerspective == null
        ? null
        : 'eyes_${facePerspective}_neutral';
    final mouthId = facePerspective == null
        ? null
        : 'mouth_${facePerspective}_smile_closed';
    final viewBoneOverrides =
        (view['bone_overrides'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};
    final transforms = <C01RigBone>[];
    final sizes = <String, C01Size2>{};
    final boneVisibility = <String, bool>{};

    for (final entry in sprites.entries) {
      final meta = entry.value as Map<String, dynamic>;
      final size = meta['target_size_px'] as List<dynamic>;
      sizes[entry.key] = C01Size2(
        (size[0] as num).toDouble(),
        (size[1] as num).toDouble(),
      );
    }

    for (final item in bonesJson) {
      final bone = item as Map<String, dynamic>;
      final id = bone['id'] as String;
      if (!visibleFace && (id == 'face_eyes' || id == 'face_mouth')) {
        boneVisibility[id] = false;
        continue;
      }
      final boneOverride =
          (viewBoneOverrides[id] as Map<String, dynamic>?) ??
          const <String, dynamic>{};
      var spriteId =
          (boneOverride['sprite'] as String?) ?? (bone['sprite'] as String);
      if (id == 'torso') spriteId = view['torso'] as String;
      if (id == 'pelvis') spriteId = view['pelvis'] as String;
      if (id == 'head') spriteId = view['head'] as String;
      if (id == 'face_eyes' && eyesId != null) spriteId = eyesId;
      if (id == 'face_mouth' && mouthId != null) spriteId = mouthId;
      final meta = sprites[spriteId] as Map<String, dynamic>;
      final useWrist = (bone['use_sprite_wrist_pivot'] ?? false) as bool;
      final wristJson = meta['wrist_pivot'] as List<dynamic>?;
      final calibratedPivot =
          (boneOverride['pivot'] as List<dynamic>?) ??
          (id == 'head'
              ? view['head_pivot'] as List<dynamic>
              : (bone['pivot'] as List<dynamic>?) ?? const [0.5, 0.5]);
      final pivotJson = useWrist && wristJson != null
          ? wristJson
          : calibratedPivot;
      final attachJson =
          (boneOverride['attach_on_parent'] as List<dynamic>?) ??
          (id == 'face_eyes'
              ? view['face_eyes_attach'] as List<dynamic>
              : id == 'face_mouth'
              ? [
                  (view['face_mouth_attach'][0] as num).toDouble() +
                      C01RigAssembly.mouthHorizontalNudge,
                  view['face_mouth_attach'][1],
                ]
              : bone['attach_on_parent'] as List<dynamic>);
      final flipX = C01RigAssembly.flipXFor(id);
      final pivotX = (pivotJson[0] as num).toDouble();
      final attachX = (attachJson[0] as num).toDouble();
      final pivot = C01Vector2(
        flipX ? 1 - pivotX : pivotX,
        (pivotJson[1] as num).toDouble(),
      );
      final attach = C01Vector2(
        flipX ? 1 - attachX : attachX,
        (attachJson[1] as num).toDouble(),
      );
      final offsetJson =
          (boneOverride['base_offset_px'] as List<dynamic>?) ??
          (bone['base_offset_px'] as List<dynamic>?) ??
          const [0, 0];
      final tint = bone['tint'] as String?;
      final localScale = id == 'torso' && widget.idle
          ? C01Vector2(
              1,
              1 +
                  (animation['torso_scale_y_amp'] as num).toDouble() *
                      math.sin(phase),
            )
          : C01Vector2.one;
      transforms.add(
        C01RigBone(
          id: id,
          parentId: bone['parent'] as String?,
          spriteId: spriteId,
          zIndex:
              widget.editorLayers[id] ??
              ((boneOverride['z_index'] ?? bone['z_index']) as num).toInt(),
          pivot: pivot,
          attachOnParent: attach,
          tint: tint,
          flipXInLocal: flipX,
          localAngleRad:
              (angles[id] ?? 0) +
              _rad(widget.editorAngles[id] ?? 0) +
              _rad(
                ((boneOverride['rotation_offset_deg'] ??
                            bone['rotation_offset_deg'] ??
                            0)
                        as num)
                    .toDouble(),
              ),
          baseRotationRad: useWrist
              ? _rad(((meta['base_rotation_deg'] ?? 0) as num).toDouble())
              : 0,
          attachmentPivot: useWrist && wristJson != null
              ? C01Vector2(
                  flipX
                      ? 1 - (wristJson[0] as num).toDouble()
                      : (wristJson[0] as num).toDouble(),
                  (wristJson[1] as num).toDouble(),
                )
              : null,
          localOffset: C01Vector2(
            (offsetJson[0] as num).toDouble() +
                (widget.editorOffsets[id]?.dx ?? 0),
            (offsetJson[1] as num).toDouble() +
                (widget.editorOffsets[id]?.dy ?? 0) -
                (id == 'arm_front_hand' ? (pose?.handReach ?? 0) * 12 : 0),
          ),
          localScale: localScale,
        ),
      );
      boneVisibility[id] =
          visibleFace || (id != 'face_eyes' && id != 'face_mouth');
    }

    final solver = const C01RigSolver();
    final solved = solver.solve(
      bonesInParentOrder: transforms,
      targetSizes: sizes,
    );
    // Editor nudges and preview animation must never change the character's
    // fit scale. Rebuild the neutral calibration transforms for fitting only;
    // draw transforms above still include all offsets and animation channels.
    final fitTransforms = widget.editorMode
        ? transforms.map((bone) {
            final editorOffset = widget.editorOffsets[bone.id] ?? Offset.zero;
            final reachOffset = bone.id == 'arm_front_hand'
                ? (pose?.handReach ?? 0) * 12
                : 0;
            return C01RigBone(
              id: bone.id,
              parentId: bone.parentId,
              spriteId: bone.spriteId,
              zIndex: bone.zIndex,
              pivot: bone.pivot,
              attachOnParent: bone.attachOnParent,
              tint: bone.tint,
              flipXInLocal: bone.flipXInLocal,
              localAngleRad:
                  bone.localAngleRad -
                  (angles[bone.id] ?? 0) -
                  _rad(widget.editorAngles[bone.id] ?? 0),
              baseRotationRad: bone.baseRotationRad,
              attachmentPivot: bone.attachmentPivot,
              localOffset: C01Vector2(
                bone.localOffset.x - editorOffset.dx,
                bone.localOffset.y - editorOffset.dy + reachOffset,
              ),
              localScale: C01Vector2.one,
            );
          }).toList()
        : transforms;
    final fitSolved = widget.editorMode
        ? solver.solve(bonesInParentOrder: fitTransforms, targetSizes: sizes)
        : solved;
    // Apply jump/celebration body motion after foot grounding so the solver
    // does not cancel the vertical movement while keeping both feet planted.
    final bodyLift = (pose?.bodyBob ?? 0) * 480;

    // Fit the neutral calibrated sprite bounds into the supplied viewport.
    // The calibrated 480px standing height is a reference, not a guarantee
    // that every pivot/attachment remains inside a 480px widget.
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final transform in fitSolved) {
      final bone = transform.bone;
      final size = sizes[bone.spriteId]!;
      final spriteWidth = size.width * transform.worldScale.x;
      final spriteHeight = size.height * transform.worldScale.y;
      final c = math.cos(transform.worldAngleRad);
      final s = math.sin(transform.worldAngleRad);
      final corners = <C01Vector2>[
        C01Vector2(-bone.pivot.x * spriteWidth, -bone.pivot.y * spriteHeight),
        C01Vector2(
          (1 - bone.pivot.x) * spriteWidth,
          -bone.pivot.y * spriteHeight,
        ),
        C01Vector2(
          -bone.pivot.x * spriteWidth,
          (1 - bone.pivot.y) * spriteHeight,
        ),
        C01Vector2(
          (1 - bone.pivot.x) * spriteWidth,
          (1 - bone.pivot.y) * spriteHeight,
        ),
      ];
      for (final corner in corners) {
        final x = transform.worldPosition.x + corner.x * c - corner.y * s;
        final y = transform.worldPosition.y + corner.x * s + corner.y * c;
        minX = math.min(minX, x);
        minY = math.min(minY, y);
        maxX = math.max(maxX, x);
        maxY = math.max(maxY, y);
      }
    }
    final boundsWidth = math.max(1.0, maxX - minX).toDouble();
    final boundsHeight = math.max(1.0, maxY - minY).toDouble();
    const viewportInset = 8.0;
    final scale = math
        .min(
          math.max(1.0, width - viewportInset * 2) / boundsWidth,
          math.max(1.0, height - viewportInset * 2) / boundsHeight,
        )
        .toDouble();
    final offsetX = (width - boundsWidth * scale) / 2 - minX * scale;
    final offsetY = (height - boundsHeight * scale) / 2 - minY * scale;

    final layers = <Widget>[];
    final drawOrder = [...solved]
      ..sort((a, b) => a.bone.zIndex.compareTo(b.bone.zIndex));
    for (final transform in drawOrder) {
      final bone = transform.bone;
      if (boneVisibility[bone.id] == false) continue;
      final meta = sprites[bone.spriteId] as Map<String, dynamic>;
      final file = meta['file'] as String;
      final size = sizes[bone.spriteId]!;
      final w = size.width * scale * transform.worldScale.x;
      final h = size.height * scale * transform.worldScale.y;
      final left =
          offsetX + transform.worldPosition.x * scale - bone.pivot.x * w;
      final top =
          offsetY +
          (transform.worldPosition.y - bodyLift) * scale -
          bone.pivot.y * h;
      Widget image = Image.asset(
        _spriteRoot + file,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: const Color(0xFF8B2525),
          child: Center(
            child:
                // l10n-ignore: Diagnostic fallback label for missing sprite file
                Text(
                  'Sprite fehlt: ${file.split('/').last}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 8),
                ),
          ),
        ),
      );
      if (bone.tint != null) {
        image = ColorFiltered(
          colorFilter: const ColorFilter.mode(
            Color(0xFFCFCFCF),
            BlendMode.modulate,
          ),
          child: image,
        );
      }
      if (bone.flipXInLocal) {
        image = Transform.flip(
          key: Key('c01-bone-flip-${bone.id}'),
          flipX: true,
          child: image,
        );
      }
      if (transform.worldAngleRad != 0) {
        image = Transform.rotate(
          key: Key('c01-bone-rotation-${bone.id}'),
          angle: transform.worldAngleRad,
          alignment: Alignment(bone.pivot.x * 2 - 1, bone.pivot.y * 2 - 1),
          child: image,
        );
      }
      layers.add(
        Positioned(
          key: Key('c01-bone-${bone.id}'),
          left: left,
          top: top,
          width: w,
          height: h,
          child: widget.editorMode
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onEditorSelect?.call(bone.id),
                  onPanUpdate: (details) => widget.onEditorDrag?.call(
                    bone.id,
                    Offset(details.delta.dx / scale, details.delta.dy / scale),
                  ),
                  child: image,
                )
              : image,
        ),
      );
    }
    return Stack(
      key: const Key('c01-character-modular-rig'),
      clipBehavior: Clip.none,
      children: layers,
    );
  }
}
