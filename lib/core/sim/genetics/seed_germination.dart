import 'package:growcrafter_academy/core/config/genetics_config.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';

/// Deterministic outcome of one seed germination attempt.
final class GerminationResult {
  /// Creates a germination result.
  const GerminationResult({
    required this.germinated,
    required this.probability,
  });

  /// Whether the seed successfully germinated.
  final bool germinated;

  /// Probability used for this attempt, from 0 to 1.
  final double probability;
}

/// Seed germination roll with temperature and moisture condition effects.
final class SeedGermination {
  /// Resolves a deterministic germination attempt.
  static GerminationResult attempt({
    required SeededRng rng,
    required double temperatureCelsius,
    required double moisturePercent,
  }) {
    if (!temperatureCelsius.isFinite ||
        temperatureCelsius < -10 ||
        temperatureCelsius > 60) {
      throw ArgumentError.value(temperatureCelsius, 'temperatureCelsius');
    }
    if (!moisturePercent.isFinite ||
        moisturePercent < 0 ||
        moisturePercent > 100) {
      throw ArgumentError.value(moisturePercent, 'moisturePercent');
    }

    final warmthQuality = _quality(
      temperatureCelsius,
      germinationTargetTemperatureCelsius,
      germinationTemperatureToleranceCelsius,
    );
    final moistureQuality = _quality(
      moisturePercent,
      germinationTargetMoisturePercent,
      germinationMoistureTolerancePercent,
    );
    final conditionQuality = (warmthQuality + moistureQuality) / 2;
    final probability =
        minimumGerminationProbability +
        (maximumGerminationProbability - minimumGerminationProbability) *
            conditionQuality;

    return GerminationResult(
      germinated: rng.chance(probability),
      probability: probability,
    );
  }
}

double _quality(double value, double target, double tolerance) =>
    (1 - (value - target).abs() / tolerance).clamp(0, 1).toDouble();
