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
  new({
    required this.factor,
    required DateTime startsAtUtc,
    required DateTime endsAtUtc,
  }) : startsAtUtc = startsAtUtc.toUtc(),
       endsAtUtc = endsAtUtc.toUtc() {
    if (!this.endsAtUtc.isAfter(this.startsAtUtc)) {
      throw ArgumentError.value(endsAtUtc, 'endsAtUtc');
    }
  }

  /// Boost multiplier.
  final SpeedFactor factor;

  /// Inclusive start instant in UTC.
  final DateTime startsAtUtc;

  /// Exclusive end instant in UTC.
  final DateTime endsAtUtc;
}

/// Persistent time settings with at most one active boost.
final class TimeSettings {
  /// Creates time settings with a permanent x1 or x2 factor.
  new({required this.permanentFactor, this.activeBoost}) {
    if (permanentFactor != SpeedFactor.x1 &&
        permanentFactor != SpeedFactor.x2) {
      throw ArgumentError.value(permanentFactor, 'permanentFactor');
    }
  }

  /// Permanent factor, restricted to x1 or x2.
  final SpeedFactor permanentFactor;

  /// Optional single boost; a replacement never stacks with the old boost.
  final BoostState? activeBoost;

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
  const new({required this.realDelta, required this.factor});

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
      final boostIsActive =
          boost != null &&
          !segmentStart.isBefore(boost.startsAtUtc) &&
          segmentStart.isBefore(boost.endsAtUtc);
      final factor = boostIsActive &&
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
