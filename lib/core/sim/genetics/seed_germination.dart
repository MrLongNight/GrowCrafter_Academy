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

/// Seed germination roll with a bounded chance affected by game conditions.
final class SeedGermination {
  /// Minimum germination chance before condition bonuses.
  static const double minimumProbability = 0.85;

  /// Maximum germination chance with ideal game conditions.
  static const double maximumProbability = 0.95;

  /// Resolves a deterministic germination attempt.
  static GerminationResult attempt({
    required SeededRng rng,
    required double conditionQuality,
  }) {
    if (!conditionQuality.isFinite ||
        conditionQuality < 0 ||
        conditionQuality > 1) {
      throw ArgumentError.value(conditionQuality, 'conditionQuality');
    }
    final probability =
        minimumProbability +
        (maximumProbability - minimumProbability) * conditionQuality;
    return GerminationResult(
      germinated: rng.chance(probability),
      probability: probability,
    );
  }
}
