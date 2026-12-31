// GrowCrafter Academy – Modulares 2D-Cutout-Character-Rig (Flutter / Flame)
// Referenz-Implementierung fuer C01_character-male (Schema v3.0.0)
//
// WICHTIGSTE ARCHITEKTUR-ENTSCHEIDUNG:
// KEINE verschachtelten SpriteComponent-Kinder fuer Bones verwenden!
// In Flame rendern Kinder immer ueber ihrem Parent – arm_back und leg_back wuerden
// daher vor torso/pelvis landen. Stattdessen trennt diese Klasse strikt:
//   1) Forward Kinematics (berechnet worldPos / worldAngle / worldScale)
//   2) Ground Clamping (setzt tiefsten Schuhpunkt exakt auf y = 0)
//   3) Flaches Z-Index-Render-Pass in render(Canvas) (z_index 10..62)

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/services.dart' show rootBundle;

double _degToRad(double deg) => deg * math.pi / 180.0;

double _lerpAngleRad(double a, double b, double t) {
  var diff = (b - a) % (2 * math.pi);
  if (diff > math.pi) diff -= 2 * math.pi;
  if (diff < -math.pi) diff += 2 * math.pi;
  return a + diff * t;
}

Color? _parseHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final clean = hex.replaceFirst('#', '');
  if (clean.length == 6) {
    return Color(int.parse('FF$clean', radix: 16));
  }
  return Color(int.parse(clean, radix: 16));
}

class SpriteMeta {
  SpriteMeta({
    required this.id,
    required this.file,
    required this.targetSize,
    this.wristPivot,
    this.baseRotationRad = 0.0,
  });

  factory SpriteMeta.fromJson(String id, Map<String, dynamic> j) {
    final sz = (j['target_size_px'] as List)
        .map((e) => (e as num).toDouble())
        .toList();
    final wp = j['wrist_pivot'] as List?;
    return SpriteMeta(
      id: id,
      file: j['file'] as String,
      targetSize: Vector2(sz[0], sz[1]),
      wristPivot: wp != null
          ? Vector2((wp[0] as num).toDouble(), (wp[1] as num).toDouble())
          : null,
      baseRotationRad: _degToRad(
        ((j['base_rotation_deg'] ?? 0.0) as num).toDouble(),
      ),
    );
  }

  final String id;
  final String file;
  final Vector2 targetSize;
  final Vector2? wristPivot;
  final double baseRotationRad;
}

class SocketDef {
  SocketDef({required this.id, required this.attach, required this.zIndex});

  final String id;
  final Vector2 attach;
  final int zIndex;
  Sprite? equippedSprite;
  Vector2? equippedSize;
  double equippedRotationRad = 0;
}

class RigBone {
  RigBone({
    required this.id,
    required this.parentId,
    required this.spriteId,
    required this.zIndex,
    required this.pivot,
    required this.attachOnParent,
    required this.baseOffset,
    this.tint,
    this.useSpriteWristPivot = false,
    this.socket,
  });

  factory RigBone.fromJson(Map<String, dynamic> j) {
    final pv =
        (j['pivot'] as List?)?.map((e) => (e as num).toDouble()).toList() ??
        [0.5, 0.5];
    final at =
        (j['attach_on_parent'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        [0.0, 0.0];
    final bo =
        (j['base_offset_px'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        [0.0, 0.0];
    SocketDef? sock;
    if (j['socket'] != null) {
      final sj = j['socket'] as Map<String, dynamic>;
      final sa = (sj['attach'] as List)
          .map((e) => (e as num).toDouble())
          .toList();
      sock = SocketDef(
        id: sj['id'] as String,
        attach: Vector2(sa[0], sa[1]),
        zIndex: (sj['z_index'] as num).toInt(),
      );
    }
    return RigBone(
      id: j['id'] as String,
      parentId: j['parent'] as String?,
      spriteId: j['sprite'] as String,
      zIndex: (j['z_index'] as num).toInt(),
      tint: _parseHexColor(j['tint'] as String?),
      useSpriteWristPivot: (j['use_sprite_wrist_pivot'] ?? false) as bool,
      pivot: Vector2(pv[0], pv[1]),
      attachOnParent: Vector2(at[0], at[1]),
      baseOffset: Vector2(bo[0], bo[1]),
      socket: sock,
    );
  }

  final String id;
  final String? parentId;
  String spriteId;
  final int zIndex;
  final Color? tint;
  final bool useSpriteWristPivot;
  Vector2 pivot;
  Vector2 attachOnParent;
  final Vector2 baseOffset;
  final SocketDef? socket;

  bool visible = true;
  double localAngleRad = 0;
  double targetAngleRad = 0;
  Vector2 localScale = Vector2.all(1);
  Vector2 targetScale = Vector2.all(1);

  // Berechnete Werte nach Forward Kinematics
  final Vector2 worldPos = Vector2.zero();
  double worldAngleRad = 0;
  final Vector2 worldScale = Vector2.all(1);
}

class CharacterRigComponent extends PositionComponent {
  CharacterRigComponent._({
    required this.config,
    required this.sprites,
    required this.spriteMeta,
    required this.bones,
  }) : boneById = {for (final b in bones) b.id: b} {
    _bonesByZ = List<RigBone>.from(bones)
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
    _applyViewMode('three_quarter');
    _applyMoodSprites();
    _solveForwardKinematics();
  }

  final Map<String, dynamic> config;
  final Map<String, Sprite> sprites;
  final Map<String, SpriteMeta> spriteMeta;
  final List<RigBone> bones;
  final Map<String, RigBone> boneById;
  late final List<RigBone> _bonesByZ;

  // Zustaende
  String _state = 'idle';
  String _viewMode = 'three_quarter';
  String _mood = 'neutral';
  bool facingLeft = false;
  bool groundClampEnabled = true;
  bool debugDrawPivots = false;

  // Timer fuer Animation, Auto-Blink, Lip-Sync & Hand-Zyklen
  double _animTime = 0;
  double _walkSpeedScale = 1;
  double _blinkCooldown = 3.5;
  double _blinkRemaining = 0;
  bool _talking = false;
  double _lipSyncTimer = 0;
  int _lipSyncIdx = 0;
  String? _forcedPhoneme;
  double _handCycleTimer = 0;
  int _handCycleIdx = 0;

  final math.Random _rng = math.Random();
  static const List<String> _talkPhonemes = [
    'parted',
    'open_ao',
    'wide_ei',
    'neutral_mbp',
    'round_uw',
    'parted',
  ];

  /// Laedt C01_character-male_rig_calibrated.json + alle 81 transparenten PNG-Sprites aus dem Asset-Ordner.
  /// Beispiel:
  ///   final rig = await CharacterRigComponent.load(
  ///     rigJsonAssetPath: 'assets/sprites/charaktere/C01_character-male/C01_character-male_rig_calibrated.json',
  ///     spriteBaseDir: 'sprites/charaktere/C01_character-male/sprites', // relativ zu Flame.images.prefix
  ///   );
  static Future<CharacterRigComponent> load({
    required String rigJsonAssetPath,
    required String spriteBaseDir,
  }) async {
    final raw = await rootBundle.loadString(rigJsonAssetPath);
    final cfg = jsonDecode(raw) as Map<String, dynamic>;

    final spritesJson = cfg['sprites'] as Map<String, dynamic>;
    final metaMap = <String, SpriteMeta>{};
    final spriteMap = <String, Sprite>{};

    for (final entry in spritesJson.entries) {
      final meta = SpriteMeta.fromJson(
        entry.key,
        entry.value as Map<String, dynamic>,
      );
      metaMap[entry.key] = meta;
      final img = await Flame.images.load('$spriteBaseDir/${meta.file}');
      spriteMap[entry.key] = Sprite(img);
    }

    final boneList = (cfg['skeleton']['bones_topological_order'] as List)
        .map((e) => RigBone.fromJson(e as Map<String, dynamic>))
        .toList();

    return CharacterRigComponent._(
      config: cfg,
      sprites: spriteMap,
      spriteMeta: metaMap,
      bones: boneList,
    );
  }

  // --- Oeffentliche Steuerungs-API ---

  void setState(String stateName, {double walkSpeedScale = 1.0}) {
    if (_state == stateName) {
      _walkSpeedScale = walkSpeedScale;
      return;
    }
    _state = stateName;
    _walkSpeedScale = walkSpeedScale;
    _animTime = 0.0;
    _handCycleTimer = 0.0;
    _handCycleIdx = 0;

    final anim =
        (config['animations'] as Map<String, dynamic>)[_state]
            as Map<String, dynamic>?;
    if (anim != null) {
      if (anim['type'] == 'view_mode_switch') {
        setViewMode(anim['view_mode'] as String);
      } else if (_viewMode == 'back') {
        setViewMode('three_quarter');
      }
      if (anim['mood'] != null) {
        setMood(anim['mood'] as String);
      }
      if (anim['hand_front'] != null) {
        setHandSprite('arm_front_hand', anim['hand_front'] as String);
      }
      if (anim['hand_back'] != null) {
        setHandSprite('arm_back_hand', anim['hand_back'] as String);
      }
    }
  }

  void setViewMode(String mode) {
    if (_viewMode == mode) return;
    _applyViewMode(mode);
    _applyMoodSprites();
  }

  void setMood(String mood) {
    if (_mood == mood) return;
    _mood = mood;
    _applyMoodSprites();
  }

  void setTalking(bool active, {String? phoneme}) {
    _talking = active;
    _forcedPhoneme = phoneme;
    if (!active) {
      _applyMoodSprites();
    }
  }

  void setHandSprite(String boneId, String handSpriteId) {
    final b = boneById[boneId];
    if (b != null && spriteMeta.containsKey(handSpriteId)) {
      b.spriteId = handSpriteId;
    }
  }

  void equipFrontItem(Sprite? item, {Vector2? size, double rotationDeg = 0.0}) {
    final s = boneById['arm_front_hand']?.socket;
    if (s == null) return;
    s.equippedSprite = item;
    s.equippedSize = size;
    s.equippedRotationRad = _degToRad(rotationDeg);
  }

  void equipOffhandItem(
    Sprite? item, {
    Vector2? size,
    double rotationDeg = 0.0,
  }) {
    final s = boneById['arm_back_hand']?.socket;
    if (s == null) return;
    s.equippedSprite = item;
    s.equippedSize = size;
    s.equippedRotationRad = _degToRad(rotationDeg);
  }

  // --- Interne View- & Face-Helfer ---

  void _applyViewMode(String mode) {
    _viewMode = mode;
    final vm =
        (config['view_modes'] as Map<String, dynamic>)[mode]
            as Map<String, dynamic>;
    boneById['torso']!.spriteId = vm['torso'] as String;
    boneById['pelvis']!.spriteId = vm['pelvis'] as String;
    final head = boneById['head']!;
    head.spriteId = vm['head'] as String;
    final hp = (vm['head_pivot'] as List)
        .map((e) => (e as num).toDouble())
        .toList();
    head.pivot.setValues(hp[0], hp[1]);

    final showFace = vm['show_face_parts'] as bool;
    final eyes = boneById['face_eyes']!;
    final mouth = boneById['face_mouth']!;
    eyes.visible = showFace;
    mouth.visible = showFace;
    if (showFace) {
      final ea = (vm['face_eyes_attach'] as List)
          .map((e) => (e as num).toDouble())
          .toList();
      final ma = (vm['face_mouth_attach'] as List)
          .map((e) => (e as num).toDouble())
          .toList();
      eyes.attachOnParent.setValues(ea[0], ea[1]);
      mouth.attachOnParent.setValues(ma[0], ma[1]);
    }
  }

  void _applyMoodSprites() {
    final vm =
        (config['view_modes'] as Map<String, dynamic>)[_viewMode]
            as Map<String, dynamic>;
    if (!(vm['show_face_parts'] as bool)) return;
    final p = vm['face_perspective_key'] as String;
    final preset =
        (config['mood_presets'] as Map<String, dynamic>)[_mood]
            as Map<String, dynamic>;

    final eyesSuffix = _blinkRemaining > 0
        ? 'blink'
        : (preset['eyes_suffix'] as String);
    boneById['face_eyes']!.spriteId = 'eyes_${p}_$eyesSuffix';

    if (!_talking) {
      boneById['face_mouth']!.spriteId = 'mouth_${p}_${preset['mouth_suffix']}';
    }
  }

  // --- Update-Loop (Pose-Berechnung + Interpolation + FaceController + FK) ---

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    _updateFaceController(dt);
    _computeTargetPose(dt);

    // Sanftes Ueberblenden (ca. 150 ms) zwischen Posen
    final transMs = ((config['pose_transition_ms'] ?? 150) as num).toDouble();
    final lerpT = (dt / (transMs / 1000.0)).clamp(0.0, 1.0);
    for (final b in bones) {
      b.localAngleRad = _lerpAngleRad(b.localAngleRad, b.targetAngleRad, lerpT);
      b.localScale.x += (b.targetScale.x - b.localScale.x) * lerpT;
      b.localScale.y += (b.targetScale.y - b.localScale.y) * lerpT;
    }

    _solveForwardKinematics();
  }

  void _updateFaceController(double dt) {
    final vm =
        (config['view_modes'] as Map<String, dynamic>)[_viewMode]
            as Map<String, dynamic>;
    if (!(vm['show_face_parts'] as bool)) return;
    final p = vm['face_perspective_key'] as String;

    // 1) Auto-Blinzeln (2.8 - 5.5 s, Dauer 120 ms)
    if (_blinkRemaining > 0) {
      _blinkRemaining -= dt;
      if (_blinkRemaining <= 0) {
        _blinkRemaining = 0;
        _applyMoodSprites();
      }
    } else {
      _blinkCooldown -= dt;
      if (_blinkCooldown <= 0) {
        _blinkRemaining = 0.12;
        _blinkCooldown = 2.8 + _rng.nextDouble() * 2.7;
        boneById['face_eyes']!.spriteId = 'eyes_${p}_blink';
      }
    }

    // 2) Lip-Sync
    if (_talking) {
      if (_forcedPhoneme != null) {
        final pmap =
            config['lip_sync']['phoneme_suffix_map'] as Map<String, dynamic>;
        final suf = (pmap[_forcedPhoneme!] ?? 'parted') as String;
        boneById['face_mouth']!.spriteId = 'mouth_${p}_$suf';
      } else {
        _lipSyncTimer -= dt;
        if (_lipSyncTimer <= 0) {
          _lipSyncTimer = 0.08 + _rng.nextDouble() * 0.05;
          _lipSyncIdx = (_lipSyncIdx + 1) % _talkPhonemes.length;
          boneById['face_mouth']!.spriteId =
              'mouth_${p}_${_talkPhonemes[_lipSyncIdx]}';
        }
      }
    }
  }

  void _computeTargetPose(double dt) {
    // Reset auf Neutral
    for (final b in bones) {
      b.targetAngleRad = 0.0;
      b.targetScale.setValues(1, 1);
    }

    final anim =
        (config['animations'] as Map<String, dynamic>)[_state]
            as Map<String, dynamic>?;
    if (anim == null) return;
    final type = anim['type'] as String;

    // Hand-Zyklus (z. B. Tablet-Wischen/Tippen/Zoomen oder Smartphone-Scrollen)
    final cycleName = anim['hand_front_cycle'] as String?;
    if (cycleName != null) {
      final cyc =
          (config['hand_cycles'] as Map<String, dynamic>)[cycleName]
              as Map<String, dynamic>;
      final stepSec = (cyc['step_ms'] as num).toDouble() / 1000.0;
      final seq = (cyc['sequence'] as List).cast<String>();
      _handCycleTimer += dt;
      if (_handCycleTimer >= stepSec) {
        _handCycleTimer = 0.0;
        _handCycleIdx = (_handCycleIdx + 1) % seq.length;
      }
      setHandSprite('arm_front_hand', seq[_handCycleIdx]);
    }

    if (_state == 'idle') {
      final amp = (anim['torso_scale_y_amp'] as num).toDouble();
      final omega = (anim['torso_scale_y_omega'] as num).toDouble();
      boneById['torso']!.targetScale.y =
          1.0 + amp * math.sin(omega * _animTime);
      boneById['head']!.targetAngleRad = _degToRad(
        (anim['head_deg_amp'] as num).toDouble() *
            math.sin(omega * 0.7 * _animTime),
      );
      final armAmp = (anim['arm_upper_deg_amp'] as num).toDouble();
      boneById['arm_front_upper']!.targetAngleRad = _degToRad(
        armAmp * math.sin(omega * _animTime),
      );
      boneById['arm_back_upper']!.targetAngleRad = _degToRad(
        -armAmp * math.sin(omega * _animTime),
      );
      final fDeg = (anim['arm_forearm_deg'] as num).toDouble();
      boneById['arm_front_forearm']!.targetAngleRad = _degToRad(fDeg);
      boneById['arm_back_forearm']!.targetAngleRad = _degToRad(fDeg);
      return;
    }

    if (type == 'procedural_cycle') {
      final omega = (anim['omega_rad_s'] as num).toDouble() * _walkSpeedScale;
      final phi = omega * _animTime;
      final thighAmp = (anim['thigh_amp_deg'] as num).toDouble();
      final shinMax = (anim['shin_bend_max_deg'] as num).toDouble();
      final shoeRatio = ((anim['shoe_counter_ratio'] ?? 0.85) as num)
          .toDouble();

      void setLeg(String prefix, double p) {
        final thighDeg = -thighAmp * math.sin(p); // negativ = Bein NACH VORN!
        final shinDeg =
            shinMax *
            math.max(0.0, math.cos(p)); // positiv = Knie beugt nach hinten!
        final shoeDeg = -(thighDeg + shinDeg) * shoeRatio;
        boneById['${prefix}_thigh']!.targetAngleRad = _degToRad(thighDeg);
        boneById['${prefix}_shin']!.targetAngleRad = _degToRad(shinDeg);
        boneById['${prefix}_shoe']!.targetAngleRad = _degToRad(shoeDeg);
      }

      setLeg('leg_front', phi);
      setLeg('leg_back', phi + math.pi);

      if (anim['fixed_arms_deg'] != null) {
        final fa = anim['fixed_arms_deg'] as Map<String, dynamic>;
        fa.forEach(
          (k, v) =>
              boneById[k]?.targetAngleRad = _degToRad((v as num).toDouble()),
        );
      } else {
        final armAmp = (anim['arm_upper_amp_deg'] as num).toDouble();
        final fBase = (anim['arm_forearm_base_deg'] as num).toDouble();
        final fSwing = ((anim['arm_forearm_swing_deg'] ?? -14.0) as num)
            .toDouble();
        void setArm(String prefix, double p) {
          boneById['${prefix}_upper']!.targetAngleRad = _degToRad(
            armAmp * math.sin(p),
          );
          boneById['${prefix}_forearm']!.targetAngleRad = _degToRad(
            fBase + fSwing * math.max(0.0, -math.sin(p)),
          );
        }

        setArm('arm_front', phi);
        setArm('arm_back', phi + math.pi);
      }

      boneById['torso']!.targetAngleRad = _degToRad(
        ((anim['torso_deg'] ?? 0.0) as num).toDouble(),
      );
      boneById['head']!.targetAngleRad = _degToRad(
        ((anim['head_deg'] ?? 0.0) as num).toDouble(),
      );
      return;
    }

    // static_hold / procedural_loop / oneshot
    if (anim['torso_deg'] != null) {
      boneById['torso']!.targetAngleRad = _degToRad(
        (anim['torso_deg'] as num).toDouble(),
      );
    }
    if (anim['head_deg'] != null) {
      boneById['head']!.targetAngleRad = _degToRad(
        (anim['head_deg'] as num).toDouble(),
      );
    }
    final bonesDeg = anim['bones_deg'] as Map<String, dynamic>?;
    if (bonesDeg != null) {
      bonesDeg.forEach((k, v) {
        boneById[k]?.targetAngleRad = _degToRad((v as num).toDouble());
      });
    }
    final wave = anim['wave_bone'] as Map<String, dynamic>?;
    if (wave != null) {
      final b = boneById[wave['id'] as String];
      if (b != null) {
        final amp = (wave['amp_deg'] as num).toDouble();
        final omega = (wave['omega'] as num).toDouble();
        b.targetAngleRad += _degToRad(amp * math.sin(omega * _animTime));
      }
    }
  }

  // --- Forward Kinematics + Ground Clamping ---

  void _solveForwardKinematics() {
    for (final b in bones) {
      final meta = spriteMeta[b.spriteId]!;
      final baseRot = b.useSpriteWristPivot ? meta.baseRotationRad : 0.0;

      if (b.parentId == null) {
        b.worldPos.setFrom(b.baseOffset);
        b.worldAngleRad = b.localAngleRad + baseRot;
        b.worldScale.setFrom(b.localScale);
        continue;
      }

      final p = boneById[b.parentId!]!;
      final pMeta = spriteMeta[p.spriteId]!;
      final pPivot = p.useSpriteWristPivot
          ? (pMeta.wristPivot ?? p.pivot)
          : p.pivot;
      final pSize = pMeta.targetSize;

      final dx = (b.attachOnParent.x - pPivot.x) * pSize.x * p.worldScale.x;
      final dy = (b.attachOnParent.y - pPivot.y) * pSize.y * p.worldScale.y;
      final c = math.cos(p.worldAngleRad);
      final s = math.sin(p.worldAngleRad);

      b.worldPos.setValues(
        p.worldPos.x + dx * c - dy * s,
        p.worldPos.y + dx * s + dy * c,
      );
      b.worldAngleRad = p.worldAngleRad + b.localAngleRad + baseRot;
      b.worldScale.setValues(
        p.worldScale.x * b.localScale.x,
        p.worldScale.y * b.localScale.y,
      );
    }

    if (groundClampEnabled) {
      var maxFootY = double.negativeInfinity;
      for (final fid in const ['leg_front_shoe', 'leg_back_shoe']) {
        final shoe = boneById[fid];
        if (shoe == null) continue;
        final sz = spriteMeta[shoe.spriteId]!.targetSize;
        final dyB = (1.0 - shoe.pivot.y) * sz.y;
        final c = math.cos(shoe.worldAngleRad);
        final s = math.sin(shoe.worldAngleRad);
        for (final fx in const [0.15, 0.85]) {
          final dxF = (fx - shoe.pivot.x) * sz.x;
          maxFootY = math.max(maxFootY, shoe.worldPos.y + dxF * s + dyB * c);
        }
      }
      if (maxFootY.isFinite) {
        for (final b in bones) {
          b.worldPos.y -= maxFootY;
        }
      }
    }
  }

  // --- Flaches Z-Index-Rendering ---

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (facingLeft) {
      canvas.scale(-1, 1);
    }

    // Erzeuge gemeinsame Render-Liste aus Bones + aktiven Socket-Items sortiert nach zIndex
    for (final b in _bonesByZ) {
      if (!b.visible) continue;

      // Falls Socket-Item knapp HINTER der Hand liegt (z_index <= bone.zIndex), zuerst zeichnen
      final sock = b.socket;
      if (sock != null &&
          sock.equippedSprite != null &&
          sock.zIndex <= b.zIndex) {
        _renderSocketItem(canvas, b, sock);
      }

      final sprite = sprites[b.spriteId];
      final meta = spriteMeta[b.spriteId];
      if (sprite == null || meta == null) continue;

      final pivot = b.useSpriteWristPivot
          ? (meta.wristPivot ?? b.pivot)
          : b.pivot;
      final sz = meta.targetSize;

      canvas.save();
      canvas.translate(b.worldPos.x, b.worldPos.y);
      canvas.rotate(b.worldAngleRad);
      canvas.scale(b.worldScale.x, b.worldScale.y);

      final paint = Paint()..filterQuality = FilterQuality.medium;
      if (b.tint != null) {
        paint.colorFilter = ColorFilter.mode(b.tint!, BlendMode.modulate);
      }
      sprite.render(
        canvas,
        position: Vector2(-pivot.x * sz.x, -pivot.y * sz.y),
        size: sz,
        overridePaint: paint,
      );

      if (debugDrawPivots) {
        canvas.drawCircle(
          Offset.zero,
          3.5,
          Paint()..color = const Color(0xFFFF0000),
        );
      }
      canvas.restore();

      // Falls Socket-Item VOR der Hand liegt (z_index > bone.zIndex), danach zeichnen
      if (sock != null &&
          sock.equippedSprite != null &&
          sock.zIndex > b.zIndex) {
        _renderSocketItem(canvas, b, sock);
      }
    }

    canvas.restore();
  }

  void _renderSocketItem(Canvas canvas, RigBone handBone, SocketDef sock) {
    final item = sock.equippedSprite!;
    final handMeta = spriteMeta[handBone.spriteId]!;
    final handPivot = handMeta.wristPivot ?? handBone.pivot;
    final hSz = handMeta.targetSize;
    final dx = (sock.attach.x - handPivot.x) * hSz.x;
    final dy = (sock.attach.y - handPivot.y) * hSz.y;
    final c = math.cos(handBone.worldAngleRad);
    final s = math.sin(handBone.worldAngleRad);

    canvas.save();
    canvas.translate(
      handBone.worldPos.x + dx * c - dy * s,
      handBone.worldPos.y + dx * s + dy * c,
    );
    canvas.rotate(handBone.worldAngleRad + sock.equippedRotationRad);
    final sz = sock.equippedSize ?? item.srcSize;
    item.render(canvas, position: Vector2(-sz.x * 0.5, -sz.y * 0.5), size: sz);
    if (debugDrawPivots) {
      canvas.drawCircle(
        Offset.zero,
        4,
        Paint()..color = const Color(0xFF00CC44),
      );
    }
    canvas.restore();
  }
}
