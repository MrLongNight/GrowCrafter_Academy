// Generation and JSON factories are grouped beside the phenotype model.
// ignore_for_file: sort_constructors_first

import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';

/// Immutable seed-specific expression of a strain's genetic traits.
final class Phenotype {
  /// Creates a validated phenotype.
  Phenotype({
    required this.heightFactor,
    required this.yieldFactor,
    required this.potencyFactor,
    required this.stressTolerance,
    required this.moldSusceptibility,
  }) {
    for (final value in [heightFactor, yieldFactor, potencyFactor]) {
      if (!value.isFinite || value <= 0) {
        throw ArgumentError(
          'Phenotype multipliers must be finite and positive.',
        );
      }
    }
    for (final value in [stressTolerance, moldSusceptibility]) {
      if (!value.isFinite || value < 0 || value > 1) {
        throw ArgumentError(
          'Phenotype resilience values must be between 0 and 1.',
        );
      }
    }
  }

  /// Relative height multiplier.
  final double heightFactor;

  /// Relative yield multiplier.
  final double yieldFactor;

  /// Relative potency multiplier.
  final double potencyFactor;

  /// Stress tolerance from 0 to 1.
  final double stressTolerance;

  /// Mold susceptibility from 0 to 1.
  final double moldSusceptibility;

  /// Generates bounded, reproducible trait variation from [rng].
  factory Phenotype.generate(
    StrainDef strain,
    SeededRng rng, {
    required String seedId,
  }) {
    if (seedId.trim().isEmpty) {
      throw ArgumentError.value(seedId, 'seedId', 'Must not be empty.');
    }
    final phenotypeRng = rng.fork('pheno:$seedId');
    double vary(double base, double spread) =>
        (base * (1 + (phenotypeRng.gaussian() * spread).clamp(-spread, spread)))
            .clamp(base * (1 - spread), base * (1 + spread));
    double varyRatio(double base, double spread) =>
        vary(base, spread).clamp(0, 1).toDouble();

    return Phenotype(
      heightFactor: vary(strain.heightFactor, 0.12),
      yieldFactor: vary(strain.yieldFactor, 0.10),
      potencyFactor: vary(strain.potencyFactor, 0.08),
      stressTolerance: varyRatio(strain.stressTolerance, 0.10),
      moldSusceptibility: varyRatio(strain.moldSusceptibility, 0.10),
    );
  }

  /// Serializes phenotype values for the savegame.
  Map<String, Object?> toJson() => {
    'heightFactor': heightFactor,
    'yieldFactor': yieldFactor,
    'potencyFactor': potencyFactor,
    'stressTolerance': stressTolerance,
    'moldSusceptibility': moldSusceptibility,
  };

  /// Restores phenotype values from JSON.
  factory Phenotype.fromJson(Map<String, Object?> json) {
    double read(String key, {double minimum = 0}) {
      final value = json[key];
      if (value is! num ||
          !value.toDouble().isFinite ||
          value < minimum ||
          (minimum == 0 &&
              value > 1 &&
              (key == 'stressTolerance' || key == 'moldSusceptibility'))) {
        throw FormatException('Invalid phenotype.$key.');
      }
      return value.toDouble();
    }

    return Phenotype(
      heightFactor: read('heightFactor', minimum: 0.01),
      yieldFactor: read('yieldFactor', minimum: 0.01),
      potencyFactor: read('potencyFactor', minimum: 0.01),
      stressTolerance: read('stressTolerance'),
      moldSusceptibility: read('moldSusceptibility'),
    );
  }
}
