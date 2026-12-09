import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// Supported simulation speed multipliers.
enum SpeedFactor {
  /// One simulation minute per real minute.
  x1,

  /// Two simulation minutes per real minute.
  x2,

  /// Three simulation minutes per real minute.
  x3,

  /// Four simulation minutes per real minute.
  x4,

  /// Six simulation minutes per real minute.
  x6,

  /// Ten simulation minutes per real minute.
  x10;

  /// Numeric multiplier represented by this factor.
  int get multiplier => switch (this) {
    SpeedFactor.x1 => 1,
    SpeedFactor.x2 => 2,
    SpeedFactor.x3 => 3,
    SpeedFactor.x4 => 4,
    SpeedFactor.x6 => 6,
    SpeedFactor.x10 => 10,
  };
}

/// A single, non-stacking time boost with an explicit UTC interval.
final class BoostState {
  /// Creates a boost and normalizes its interval to UTC.
  BoostState({
    required this.factor,
    required DateTime startsAtUtc,
    required DateTime endsAtUtc,
    Map<String, Object?> additionalFields = const {},
  }) : startsAtUtc = startsAtUtc.toUtc(),
       endsAtUtc = endsAtUtc.toUtc(),
       additionalFields = freezeJsonObject(additionalFields) {
    if (!this.endsAtUtc.isAfter(this.startsAtUtc)) {
      throw ArgumentError.value(endsAtUtc, 'endsAtUtc');
    }
  }

  /// Restores a boost from its persistent JSON representation.
  factory BoostState.fromJson(Map<String, Object?> json) {
    final factor = _readSpeedFactor(json['factor'], 'boost.factor');
    final startsAtUtc = _readUtcDate(json['startsAtUtc'], 'boost.startsAtUtc');
    final endsAtUtc = _readUtcDate(json['endsAtUtc'], 'boost.endsAtUtc');
    if (!endsAtUtc.isAfter(startsAtUtc)) {
      throw const FormatException('Invalid active boost interval.');
    }
    return BoostState(
      factor: factor,
      startsAtUtc: startsAtUtc,
      endsAtUtc: endsAtUtc,
      additionalFields: jsonAdditionalFields(
        json,
        const {'factor', 'startsAtUtc', 'endsAtUtc'},
      ),
    );
  }

  /// Boost multiplier.
  final SpeedFactor factor;

  /// Inclusive start instant in UTC.
  final DateTime startsAtUtc;

  /// Exclusive end instant in UTC.
  final DateTime endsAtUtc;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with selected boost fields changed.
  BoostState copyWith({
    SpeedFactor? factor,
    DateTime? startsAtUtc,
    DateTime? endsAtUtc,
    Map<String, Object?>? additionalFields,
  }) => BoostState(
    factor: factor ?? this.factor,
    startsAtUtc: startsAtUtc ?? this.startsAtUtc,
    endsAtUtc: endsAtUtc ?? this.endsAtUtc,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes this boost to JSON-compatible values.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'factor': factor.name,
    'startsAtUtc': startsAtUtc.toIso8601String(),
    'endsAtUtc': endsAtUtc.toIso8601String(),
  };
}

/// Persistent time settings with at most one active boost.
final class TimeSettings {
  /// Creates time settings with a permanent x1 or x2 factor.
  TimeSettings({
    required this.permanentFactor,
    this.activeBoost,
    Map<String, Object?> additionalFields = const {},
  }) : additionalFields = freezeJsonObject(additionalFields) {
    if (permanentFactor != SpeedFactor.x1 &&
        permanentFactor != SpeedFactor.x2) {
      throw ArgumentError.value(permanentFactor, 'permanentFactor');
    }
  }

  /// Restores permanent and temporary time settings from JSON.
  factory TimeSettings.fromJson(Map<String, Object?> json) {
    final permanentFactor = _readSpeedFactor(
      json['permanentFactor'],
      'time.permanentFactor',
    );
    if (permanentFactor != SpeedFactor.x1 &&
        permanentFactor != SpeedFactor.x2) {
      throw const FormatException('Invalid time.permanentFactor value.');
    }
    final rawBoost = json['activeBoost'];
    final activeBoost = rawBoost == null
        ? null
        : BoostState.fromJson(readJsonObject(rawBoost, 'time.activeBoost'));
    return TimeSettings(
      permanentFactor: permanentFactor,
      activeBoost: activeBoost,
      additionalFields: jsonAdditionalFields(
        json,
        const {'permanentFactor', 'activeBoost'},
      ),
    );
  }

  /// Permanent factor, restricted to x1 or x2.
  final SpeedFactor permanentFactor;

  /// Optional single boost; a replacement never stacks with the old boost.
  final BoostState? activeBoost;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with selected time settings changed.
  TimeSettings copyWith({
    SpeedFactor? permanentFactor,
    BoostState? activeBoost,
    bool clearActiveBoost = false,
    Map<String, Object?>? additionalFields,
  }) => TimeSettings(
    permanentFactor: permanentFactor ?? this.permanentFactor,
    activeBoost: clearActiveBoost ? null : activeBoost ?? this.activeBoost,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes the permanent factor and optional boost to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'permanentFactor': permanentFactor.name,
    'activeBoost': activeBoost?.toJson(),
  };

  /// Returns settings with [boost] replacing any existing active boost.
  TimeSettings withActiveBoost(BoostState boost) =>
      copyWith(activeBoost: boost);

  /// Returns settings without an active boost.
  TimeSettings withoutActiveBoost() => copyWith(clearActiveBoost: true);
}

/// Typed name for the persisted time settings held by [GameState].
typedef TimeState = TimeSettings;

/// One contiguous real-time interval evaluated at a single speed factor.
final class TimeSegment {
  /// Creates a time segment.
  const TimeSegment({required this.realDelta, required this.factor});

  /// Elapsed real time represented by this segment.
  final Duration realDelta;

  /// Effective factor for this segment.
  final SpeedFactor factor;

  /// Simulation time produced by this segment.
  Duration get simDelta => realDelta * factor.multiplier;
}

/// Splits UTC intervals at boost boundaries and reports boost expiry.
abstract final class TimeController {
  /// Builds ordered time segments from [fromUtc] up to [toUtc].
  ///
  /// The effective factor is the maximum of the permanent factor and the
  /// boost factor. A boost expiry inside or at the end of the interval emits
  /// one [BoostExpired] event. Non-positive intervals return no segments.
  static List<TimeSegment> segments(
    DateTime fromUtc,
    DateTime toUtc,
    TimeSettings settings, {
    void Function(GameEvent event)? onEvent,
  }) {
    final start = fromUtc.toUtc();
    final end = toUtc.toUtc();
    if (!end.isAfter(start)) return const [];
    final boost = settings.activeBoost;
    final boundaries = <DateTime>[start, end];
    if (boost != null) {
      if (boost.startsAtUtc.isAfter(start) &&
          boost.startsAtUtc.isBefore(end)) {
        boundaries.add(boost.startsAtUtc);
      }
      if (boost.endsAtUtc.isAfter(start) &&
          boost.endsAtUtc.isBefore(end)) {
        boundaries.add(boost.endsAtUtc);
      }
    }
    boundaries.sort();
    final result = <TimeSegment>[];
    for (var index = 0; index < boundaries.length - 1; index++) {
      final segmentStart = boundaries[index];
      final segmentEnd = boundaries[index + 1];
      final factor =
          boost != null &&
              !segmentStart.isBefore(boost.startsAtUtc) &&
              segmentStart.isBefore(boost.endsAtUtc) &&
              boost.factor.multiplier >
                  settings.permanentFactor.multiplier
          ? boost.factor
          : settings.permanentFactor;
      result.add(
        TimeSegment(
          realDelta: segmentEnd.difference(segmentStart),
          factor: factor,
        ),
      );
    }
    if (boost != null &&
        boost.endsAtUtc.isAfter(start) &&
        !boost.endsAtUtc.isAfter(end)) {
      onEvent?.call(const BoostExpired());
    }
    return List<TimeSegment>.unmodifiable(result);
  }
}

SpeedFactor _readSpeedFactor(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Missing or invalid $field value.');
  }
  for (final factor in SpeedFactor.values) {
    if (factor.name == value) return factor;
  }
  throw FormatException('Unknown $field value.');
}

DateTime _readUtcDate(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Missing or invalid $field timestamp.');
  }
  try {
    return DateTime.parse(value).toUtc();
  } on FormatException {
    throw FormatException('Missing or invalid $field timestamp.');
  }
}
