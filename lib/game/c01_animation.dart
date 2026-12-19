import 'dart:math' as math;

/// Locomotion is persistent; one-shot actions temporarily override it.
enum C01Locomotion { idle, walk }

enum C01ClipMode { loop, oneShot }

/// A normalized pose for the modular C01 rig. Values are rig-space parameters,
/// not screen pixels, so the renderer remains responsible for layout.
class C01Pose {
  const C01Pose({
    this.leftArm = 0,
    this.rightArm = 0,
    this.leftLeg = 0,
    this.rightLeg = 0,
    this.torsoLean = 0,
    this.headTilt = 0,
    this.bodyBob = 0,
    this.handReach = 0,
  });

  final double leftArm;
  final double rightArm;
  final double leftLeg;
  final double rightLeg;
  final double torsoLean;
  final double headTilt;
  final double bodyBob;
  final double handReach;

  static const neutral = C01Pose();

  static C01Pose lerp(C01Pose a, C01Pose b, double t) => C01Pose(
    leftArm: _mix(a.leftArm, b.leftArm, t),
    rightArm: _mix(a.rightArm, b.rightArm, t),
    leftLeg: _mix(a.leftLeg, b.leftLeg, t),
    rightLeg: _mix(a.rightLeg, b.rightLeg, t),
    torsoLean: _mix(a.torsoLean, b.torsoLean, t),
    headTilt: _mix(a.headTilt, b.headTilt, t),
    bodyBob: _mix(a.bodyBob, b.bodyBob, t),
    handReach: _mix(a.handReach, b.handReach, t),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is C01Pose &&
          leftArm == other.leftArm &&
          rightArm == other.rightArm &&
          leftLeg == other.leftLeg &&
          rightLeg == other.rightLeg &&
          torsoLean == other.torsoLean &&
          headTilt == other.headTilt &&
          bodyBob == other.bodyBob &&
          handReach == other.handReach;

  @override
  int get hashCode => Object.hash(
        leftArm,
        rightArm,
        leftLeg,
        rightLeg,
        torsoLean,
        headTilt,
        bodyBob,
        handReach,
      );

  static double _mix(double a, double b, double t) => a + (b - a) * t;
}

typedef C01Easing = double Function(double value);

double c01Linear(double value) => value;
double c01EaseInOut(double value) => value < 0.5
    ? 2 * value * value
    : (1 - math.pow(-2 * value + 2, 2) / 2).toDouble();

/// A pose keyframe at a normalized point in a clip's duration.
class C01Keyframe {
  const C01Keyframe(this.at, this.pose, {this.easing = c01EaseInOut});

  final double at;
  final C01Pose pose;
  final C01Easing easing;
}

/// Reusable, data-driven clip. Keyframes must be ordered from 0 to 1.
class C01AnimationClip {
  C01AnimationClip({
    required this.id,
    required this.duration,
    required this.keyframes,
    this.mode = C01ClipMode.oneShot,
    this.priority = 10,
    this.blendIn = const Duration(milliseconds: 100),
    this.blendOut = const Duration(milliseconds: 120),
  }) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
    if (blendIn.isNegative || blendOut.isNegative) {
      throw ArgumentError('Blend durations must not be negative.');
    }
    if (duration <= Duration.zero) {
      throw ArgumentError.value(duration, 'duration');
    }
    if (keyframes.length < 2 ||
        keyframes.first.at != 0 ||
        keyframes.last.at != 1) {
      throw ArgumentError('A clip requires keyframes at 0 and 1.');
    }
    for (var i = 1; i < keyframes.length; i++) {
      if (keyframes[i].at <= keyframes[i - 1].at) {
        throw ArgumentError('Keyframes must be strictly ordered.');
      }
    }
  }

  final String id;
  final Duration duration;
  final List<C01Keyframe> keyframes;
  final C01ClipMode mode;
  final int priority;
  final Duration blendIn;
  final Duration blendOut;

  C01Pose sample(double progress) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    for (var i = 1; i < keyframes.length; i++) {
      final next = keyframes[i];
      if (t <= next.at) {
        final previous = keyframes[i - 1];
        final local = (t - previous.at) / (next.at - previous.at);
        return C01Pose.lerp(previous.pose, next.pose, next.easing(local));
      }
    }
    return keyframes.last.pose;
  }
}

/// Shared clip library. Clips are composed from the same rig-space channels.
class C01AnimationLibrary {
  C01AnimationLibrary._();

  static final Map<String, C01AnimationClip> clips = Map.unmodifiable({
    'turn': _clip('turn', 420, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(0.5, C01Pose(headTilt: 0.12, torsoLean: 0.08)),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'face_target': _clip('face_target', 420, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(0.5, C01Pose(headTilt: 0.12, torsoLean: 0.08)),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'interact_reach': _clip('interact_reach', 620, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.45,
        C01Pose(rightArm: -0.55, torsoLean: 0.10, handReach: 1),
      ),
      const C01Keyframe(
        0.72,
        C01Pose(rightArm: -0.48, torsoLean: 0.08, handReach: 1),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'inspect': _clip('inspect', 900, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(0.35, C01Pose(torsoLean: 0.16, headTilt: 0.18)),
      const C01Keyframe(0.7, C01Pose(torsoLean: 0.16, headTilt: -0.12)),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'use_tool': _clip('use_tool', 760, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(0.35, C01Pose(rightArm: -0.42, handReach: 0.8)),
      const C01Keyframe(0.65, C01Pose(rightArm: -0.30, handReach: 1)),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'water': _clip('water', 1100, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.25,
        C01Pose(rightArm: -0.50, torsoLean: 0.12, handReach: 1),
      ),
      const C01Keyframe(
        0.75,
        C01Pose(rightArm: -0.35, torsoLean: 0.16, handReach: 1),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'plant_seed': _clip('plant_seed', 1250, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.35,
        C01Pose(torsoLean: 0.30, leftLeg: 0.18, rightLeg: -0.18),
      ),
      const C01Keyframe(
        0.72,
        C01Pose(torsoLean: 0.34, leftArm: 0.25, rightArm: -0.35, handReach: 1),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'harvest': _clip('harvest', 1050, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(0.3, C01Pose(torsoLean: 0.24, rightArm: -0.35)),
      const C01Keyframe(
        0.65,
        C01Pose(torsoLean: 0.18, rightArm: -0.58, handReach: 1),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'carry': _clip('carry', 900, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.35,
        C01Pose(
          leftArm: -0.28,
          rightArm: 0.28,
          torsoLean: 0.04,
          handReach: 0.45,
        ),
      ),
      const C01Keyframe(
        0.75,
        C01Pose(
          leftArm: -0.24,
          rightArm: 0.24,
          torsoLean: 0.03,
          handReach: 0.45,
        ),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'place': _clip('place', 820, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.4,
        C01Pose(rightArm: -0.38, torsoLean: 0.18, handReach: 0.8),
      ),
      const C01Keyframe(
        0.72,
        C01Pose(rightArm: -0.52, torsoLean: 0.12, handReach: 1),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'jump': _clip('jump', 780, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.28,
        C01Pose(
          leftLeg: -0.22,
          rightLeg: -0.22,
          leftArm: 0.55,
          rightArm: -0.55,
          torsoLean: -0.06,
        ),
      ),
      const C01Keyframe(
        0.58,
        C01Pose(
          leftLeg: 0.18,
          rightLeg: 0.18,
          leftArm: 0.7,
          rightArm: -0.7,
          torsoLean: -0.04,
          bodyBob: 0.28,
        ),
      ),
      const C01Keyframe(
        0.82,
        C01Pose(
          leftLeg: 0.08,
          rightLeg: 0.08,
          leftArm: 0.28,
          rightArm: -0.28,
          bodyBob: 0.12,
        ),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'celebrate': _clip('celebrate', 900, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.5,
        C01Pose(leftArm: 0.85, rightArm: -0.85, bodyBob: -0.12),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
    'react': _clip('react', 520, [
      const C01Keyframe(0, C01Pose.neutral),
      const C01Keyframe(
        0.3,
        C01Pose(leftArm: 0.22, rightArm: -0.22, headTilt: 0.18),
      ),
      const C01Keyframe(1, C01Pose.neutral),
    ]),
  });

  static C01AnimationClip _clip(
    String id,
    int milliseconds,
    List<C01Keyframe> frames,
  ) => C01AnimationClip(
    id: id,
    duration: Duration(milliseconds: milliseconds),
    keyframes: List.unmodifiable(frames),
    priority: id == 'celebrate' ? 30 : (id == 'react' ? 5 : 10),
  );
}

/// Optional scene/gameplay context carried with an animation request.
///
/// [sceneId] and [targetId] mirror the stable identifiers in
/// GameplayInteraction; [targetX] and [targetY] remain normalized scene space.
/// The animation layer deliberately does not import or depend on GAME-04.
class C01ActionContext {
  const C01ActionContext({
    this.targetX,
    this.targetY,
    this.sceneId,
    this.targetId,
    this.objectId,
  });

  /// Normalized scene coordinates when a scene supplies a target.
  final double? targetX;
  final double? targetY;

  /// Canonical scene and hotspot identifiers from the gameplay event.
  final String? sceneId;
  final String? targetId;

  /// Optional domain object identifier when distinct from the hotspot.
  final String? objectId;
}

/// Stateful playback coordinator independent of Flutter's ticker lifecycle.
/// Call [advance] with frame deltas from a Ticker/AnimationController.
class C01AnimationPlayer {
  C01AnimationPlayer({
    this.reducedMotion = false,
    this.locomotion = C01Locomotion.idle,
    Map<String, C01AnimationClip>? clips,
  }) : clips = Map.unmodifiable(clips ?? C01AnimationLibrary.clips);

  final Map<String, C01AnimationClip> clips;
  C01Locomotion locomotion;
  bool reducedMotion;
  C01AnimationClip? _active;
  Duration _elapsed = Duration.zero;
  C01ActionContext? _activeContext;
  C01Pose _lastPose = C01Pose.neutral;
  C01Pose _blendFrom = C01Pose.neutral;
  Duration _blendElapsed = Duration.zero;
  Duration _blendDuration = Duration.zero;
  bool _blendingOut = false;

  C01ActionContext? get activeContext => _activeContext;
  String? get activeActionId => _active?.id;
  bool get isActionPlaying => _active != null;

  /// Starts any registered clip, including persistent looping clips.
  bool playClip(String clipId, {int? priority}) {
    if (reducedMotion) return false;
    final clip = clips[clipId];
    if (clip == null) return false;
    final requestedPriority = priority ?? clip.priority;
    if (_active != null && requestedPriority < _active!.priority) {
      return false;
    }
    _active = priority == null
        ? clip
        : C01AnimationClip(
            id: clip.id,
            duration: clip.duration,
            keyframes: clip.keyframes,
            mode: clip.mode,
            priority: priority,
            blendIn: clip.blendIn,
            blendOut: clip.blendOut,
          );
    _elapsed = Duration.zero;
    _activeContext = null;
    _blendFrom = _lastPose;
    _blendElapsed = Duration.zero;
    _blendDuration = clip.blendIn;
    _blendingOut = false;
    return true;
  }

  /// Starts a gameplay action. Looping clips must use [playClip].
  bool playAction(String actionId, {C01ActionContext? context, int? priority}) {
    final clip = clips[actionId];
    if (clip == null || clip.mode != C01ClipMode.oneShot) return false;
    final started = playClip(actionId, priority: priority);
    if (started) _activeContext = context;
    return started;
  }

  void setLocomotion(C01Locomotion state) => locomotion = state;

  /// Cancels the active one-shot without changing the persistent locomotion.
  void cancelAction({bool immediate = false}) {
    final action = _active;
    _active = null;
    _activeContext = null;
    _elapsed = Duration.zero;
    if (immediate || action == null || action.blendOut == Duration.zero) {
      _blendElapsed = Duration.zero;
      _blendDuration = Duration.zero;
      _blendingOut = false;
      if (immediate) _lastPose = C01Pose.neutral;
      return;
    }
    _blendFrom = _lastPose;
    _blendElapsed = Duration.zero;
    _blendDuration = action.blendOut;
    _blendingOut = true;
  }

  /// Advances playback and returns the composed pose for this frame.
  C01Pose advance(Duration delta) {
    if (delta.isNegative) {
      throw ArgumentError.value(delta, 'delta', 'Must not be negative.');
    }
    if (reducedMotion) {
      _active = null;
      _activeContext = null;
      _elapsed = Duration.zero;
      _blendingOut = false;
      _blendDuration = Duration.zero;
      _lastPose = C01Pose.neutral;
      return _lastPose;
    }
    final action = _active;
    if (action != null) {
      _elapsed += delta;
      final complete =
          action.mode == C01ClipMode.oneShot && _elapsed >= action.duration;
      final sampleTime = action.mode == C01ClipMode.loop
          ? _elapsed.inMicroseconds % action.duration.inMicroseconds
          : _elapsed.inMicroseconds.clamp(0, action.duration.inMicroseconds);
      final sampled = action.sample(
        sampleTime / action.duration.inMicroseconds,
      );
      _blendElapsed += delta;
      final blendProgress = _blendDuration == Duration.zero
          ? 1.0
          : (_blendElapsed.inMicroseconds / _blendDuration.inMicroseconds)
                .clamp(0.0, 1.0)
                .toDouble();
      final pose = C01Pose.lerp(_blendFrom, sampled, blendProgress);
      _lastPose = pose;
      if (complete) {
        _active = null;
        _activeContext = null;
        _elapsed = Duration.zero;
        _blendFrom = pose;
        _blendElapsed = Duration.zero;
        _blendDuration = action.blendOut;
        _blendingOut = _blendDuration > Duration.zero;
      }
      return pose;
    }

    C01Pose locomotionPose;
    if (locomotion == C01Locomotion.idle) {
      locomotionPose = C01Pose.neutral;
    } else {
      final phase = (_elapsed + delta).inMicroseconds / 750000 * math.pi * 2;
      _elapsed += delta;
      final swing = math.sin(phase) * 0.12;
      locomotionPose = C01Pose(
        leftArm: -swing,
        rightArm: swing,
        leftLeg: swing * 0.8,
        rightLeg: -swing * 0.8,
        bodyBob: math.sin(phase * 2) * 0.025,
      );
    }
    if (_blendingOut) {
      _blendElapsed += delta;
      final progress =
          (_blendElapsed.inMicroseconds / _blendDuration.inMicroseconds)
              .clamp(0.0, 1.0)
              .toDouble();
      locomotionPose = C01Pose.lerp(_blendFrom, locomotionPose, progress);
      if (progress >= 1) _blendingOut = false;
    }
    _lastPose = locomotionPose;
    return locomotionPose;
  }
}
