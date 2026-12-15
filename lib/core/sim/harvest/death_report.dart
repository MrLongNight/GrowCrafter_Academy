import 'package:growcrafter_academy/core/config/diagnosis_config.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

/// Stable learning-content links for common plant-death causes.
abstract final class DeathLearningIds {
  /// Watering and moisture management.
  static const String watering = 'indoor_basics_watering';

  /// Nutrient and fertilizer management.
  static const String nutrients = 'indoor_basics_fertilizing';

  /// Temperature and humidity management.
  static const String climate = 'indoor_basics_climate_weather';

  /// Lighting setup and schedule.
  static const String lighting = 'indoor_basics_light';

  /// Substrate and pot selection.
  static const String substrate = 'indoor_basics_soil_pots';

  /// Seed selection and germination.
  static const String genetics = 'indoor_basics_seeds_genetics';
}

/// One immutable environmental sample from the days before plant death.
final class DeathTimelinePoint {
  /// Creates a validated timeline sample.
  factory DeathTimelinePoint({
    required int timeSeconds,
    required double moisturePercent,
    required double temperatureCelsius,
    required double humidityPercent,
    required double stressPercent,
  }) {
    if (timeSeconds < 0 ||
        !moisturePercent.isFinite ||
        moisturePercent < 0 ||
        moisturePercent > 100 ||
        !temperatureCelsius.isFinite ||
        !humidityPercent.isFinite ||
        humidityPercent < 0 ||
        humidityPercent > 100 ||
        !stressPercent.isFinite ||
        stressPercent < 0 ||
        stressPercent > 100) {
      throw ArgumentError('Invalid death timeline sample.');
    }
    return DeathTimelinePoint._(
      timeSeconds: timeSeconds,
      moisturePercent: moisturePercent,
      temperatureCelsius: temperatureCelsius,
      humidityPercent: humidityPercent,
      stressPercent: stressPercent,
    );
  }

  const DeathTimelinePoint._({
    required this.timeSeconds,
    required this.moisturePercent,
    required this.temperatureCelsius,
    required this.humidityPercent,
    required this.stressPercent,
  });

  /// Simulation timestamp of this sample.
  final int timeSeconds;

  /// Substrate moisture at the sample time.
  final double moisturePercent;

  /// Room temperature at the sample time.
  final double temperatureCelsius;

  /// Relative humidity at the sample time.
  final double humidityPercent;

  /// Plant stress at the sample time.
  final double stressPercent;
}

/// A learning link explaining one contributing condition.
final class DeathLearningRecommendation {
  /// Creates a death-report learning recommendation.
  const DeathLearningRecommendation({
    required this.contentId,
    required this.reason,
  });

  /// Stable learning-content identifier.
  final String contentId;

  /// Stable reason key for localized presentation.
  final String reason;
}

/// Immutable explanation of a plant death and its recent conditions.
final class DeathReport {
  /// Creates a report from a death event and recent environmental samples.
  factory DeathReport.create({
    required PlantDied event,
    required int deathTimeSeconds,
    List<DeathTimelinePoint> timeline = const [],
  }) {
    if (deathTimeSeconds < 0) {
      throw ArgumentError.value(deathTimeSeconds, 'deathTimeSeconds');
    }
    final lookbackStart = deathTimeSeconds - deathReportLookbackSeconds;
    final recent =
        timeline
            .where(
              (point) =>
                  point.timeSeconds >= lookbackStart &&
                  point.timeSeconds <= deathTimeSeconds,
            )
            .toList()
          ..sort(
            (left, right) => left.timeSeconds.compareTo(right.timeSeconds),
          );
    final retainedTimeline = recent.length <= deathReportMaximumTimelinePoints
        ? recent
        : recent.sublist(recent.length - deathReportMaximumTimelinePoints);
    final factors = event.contributingFactors
        .map(
          (factor) =>
              factor == 'highHumidity' ? 'excessHumidity' : factor,
        )
        .toSet()
        .take(deathReportMaximumFactors)
        .toList();
    final recommendations = <DeathLearningRecommendation>[];
    final seen = <String>{};
    void add(String id, String reason) {
      if (id.isNotEmpty && seen.add(id)) {
        recommendations.add(
          DeathLearningRecommendation(contentId: id, reason: reason),
        );
      }
    }

    final directLink = event.learnLinkId;
    if (directLink != null) add(directLink, 'death_cause');
    for (final factor in factors) {
      final id = _factorLearningIds[factor];
      if (id != null) add(id, 'factor_$factor');
    }
    if (recommendations.isEmpty) {
      add(_causeLearningIds[event.cause]!, 'death_cause');
    }
    return DeathReport._(
      cause: event.cause,
      deathTimeSeconds: deathTimeSeconds,
      timeline: List.unmodifiable(retainedTimeline),
      contributingFactors: List.unmodifiable(factors),
      recommendations: List.unmodifiable(recommendations),
    );
  }

  const DeathReport._({
    required this.cause,
    required this.deathTimeSeconds,
    required this.timeline,
    required this.contributingFactors,
    required this.recommendations,
  });

  static const Map<String, String> _factorLearningIds = {
    'underwatering': DeathLearningIds.watering,
    'overwatering': DeathLearningIds.watering,
    'nutrientDeficiency': DeathLearningIds.nutrients,
    'nutrientBurn': DeathLearningIds.nutrients,
    'heatStress': DeathLearningIds.climate,
    'coldStress': DeathLearningIds.climate,
    'excessHumidity': DeathLearningIds.climate,
    'lowHumidity': DeathLearningIds.climate,
    'moldPressure': DeathLearningIds.climate,
    'lightInsufficient': DeathLearningIds.lighting,
    'lightTooClose': DeathLearningIds.lighting,
    'substratePhStress': DeathLearningIds.substrate,
    'germinationFailed': DeathLearningIds.genetics,
  };

  static const Map<PlantDeathCause, String> _causeLearningIds = {
    PlantDeathCause.neglect: DeathLearningIds.watering,
    PlantDeathCause.rootRot: DeathLearningIds.watering,
    PlantDeathCause.nutrientBurn: DeathLearningIds.nutrients,
    PlantDeathCause.mold: DeathLearningIds.climate,
    PlantDeathCause.heat: DeathLearningIds.climate,
    PlantDeathCause.cold: DeathLearningIds.climate,
    PlantDeathCause.other: DeathLearningIds.genetics,
  };

  /// Typed reason the plant died.
  final PlantDeathCause cause;

  /// Simulation timestamp when death occurred.
  final int deathTimeSeconds;

  /// Ordered environmental samples retained from the final seven days.
  final List<DeathTimelinePoint> timeline;

  /// Up to three stable contributing-factor identifiers.
  final List<String> contributingFactors;

  /// Deduplicated learning links relevant to the cause and factors.
  final List<DeathLearningRecommendation> recommendations;
}
