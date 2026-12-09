import 'package:growcrafter_academy/core/events/game_event.dart';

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
  }) : startsAtUtc = startsAtUtc.toUtc(),
       endsAtUtc = endsAtUtc.toUtc() {
    if (!this.endsAtUtc.isAfter(this.startsAtUtc)) {
      throw ArgumentError.value(endsAtUtc, 'endsAtUtc');
    }
  }

  /// Restores a boost from its persistent JSON representation.
  factory BoostState.fromJson(Map<String, Object?> json) {
    final factor = _readSpeedFactor(json['factor'], 'boost.factor');
    final startsAtUtc = _readUtcDate(json['startsAtUtc'], 'boost.startsAtUtc');
    final endsAtUtc = _readUtcDate(json['endsAtUtc'], 'boost.endsAtUtc');
    try {
      return BoostState(
        factor: factor,
        startsAtUtc: startsAtUtc,
        endsAtUtc: endsAtUtc,
      );
    } on ArgumentError {
      throw const FormatException('Invalid active boost interval.');
    }
  }

  /// Boost multiplier.
  final SpeedFactor factor;

  /// Inclusive start instant in UTC.
  final DateTime startsAtUtc;

  /// Exclusive end instant in UTC.
  final DateTime endsAtUtc;

  /// Serializes this boost to JSON-compatible values.
  Map<String, Object?> toJson() => <String, Object?>{
    'factor': factor.name,
    'startsAtUtc': startsAtUtc.toIso8601String(),
    'endsAtUtc': endsAtUtc.toIso8601String(),
  };
}

/// Persistent time settings with at most one active boost.
final class TimeSettings {
  /// Creates time settings with a permanent x1 or x2 factor.
  TimeSettings({required this.permanentFactor, this.activeBoost}) {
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
        : BoostState.fromJson(_readJsonMap(rawBoost, 'time.activeBoost'));
    return TimeSettings(
      permanentFactor: permanentFactor,
      activeBoost: activeBoost,
    );
  }

  /// Permanent factor, restricted to x1 or x2.
  final SpeedFactor permanentFactor;

  /// Optional single boost; a replacement never stacks with the old boost.
  final BoostState? activeBoost;

  /// Serializes the permanent factor and optional boost to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'permanentFactor': permanentFactor.name,
    'activeBoost': activeBoost?.toJson(),
  };

  /// Returns settings with [boost] replacing any existing active boost.
  TimeSettings withActiveBoost(BoostState boost) {
    return TimeSettings(permanentFactor: permanentFactor, activeBoost: boost);
  }

  /// Returns settings without an active boost.
  TimeSettings withoutActiveBoost() {
    return TimeSettings(permanentFactor: permanentFactor);
  }
}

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
    if (!end.isAfter(start)) {
      return const [];
    }

    final boost = settings.activeBoost;
    final boundaries = <DateTime>[start, end];
    if (boost != null) {
      if (boost.startsAtUtc.isAfter(start) && boost.startsAtUtc.isBefore(end)) {
        boundaries.add(boost.startsAtUtc);
      }
      if (boost.endsAtUtc.isAfter(start) && boost.endsAtUtc.isBefore(end)) {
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
              boost.factor.multiplier > settings.permanentFactor.multiplier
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

Map<String, Object?> _readJsonMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Missing or invalid $field object.');
  }
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException('Invalid key in $field object.');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

SpeedFactor _readSpeedFactor(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Missing or invalid $field value.');
  }
  for (final factor in SpeedFactor.values) {
    if (factor.name == value) {
      return factor;
    }
  }
  throw FormatException('Unknown $field value: $value.');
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
