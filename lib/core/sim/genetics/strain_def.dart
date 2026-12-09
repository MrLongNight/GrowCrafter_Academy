/// Stable strain classification used by the simulation catalog.
enum StrainType {
  /// Seed may produce either sex.
  /// Seed may produce either sex; selectable only after the later genetics phase.
  regular,

  /// Photoperiod-dependent fictional cultivar.
  /// Photoperiod-dependent feminized variety.
  feminized,

  /// Automatically transitions according to its age.
  /// Automatically flowering variety.
  auto,
}

/// Review state required for catalog content.
enum StrainReviewStatus {
  /// Approved for the selectable catalog.
  approved,

  /// Awaiting content review.
  pending,

  /// Rejected and unavailable for gameplay.
  rejected,
}

/// Immutable definition for one fictional plant variety.
final class StrainDef {
  /// Creates a validated strain definition.
  StrainDef({
    required this.id,
    required this.nameKey,
    required this.type,
    required this.floweringDays,
    required this.vegRecommendedDays,
    required this.yieldFactor,
    required this.potencyFactor,
    required Map<String, double> terpeneProfile,
    required this.heightFactor,
    required this.stressTolerance,
    required this.moldSusceptibility,
    required this.priceTier,
    required this.status,
    required this.reviewNote,
  }) : terpeneProfile = Map<String, double>.unmodifiable(terpeneProfile);

  /// Stable catalog identifier.
  final String id;

  /// Localization key; no display text is stored in Core.
  final String nameKey;

  /// Growth behavior.
  final StrainType type;

  /// Expected flowering duration in simulation days.
  final int floweringDays;

  /// Recommended vegetative duration in simulation days.
  final int vegRecommendedDays;

  /// Relative harvest-yield multiplier.
  final double yieldFactor;

  /// Relative potency multiplier used by abstract game scoring.
  final double potencyFactor;

  /// Relative terpene profile, keyed by fictional aroma family.
  final Map<String, double> terpeneProfile;

  /// Relative height multiplier.
  final double heightFactor;

  /// Ability to tolerate environmental stress, from 0 to 1.
  final double stressTolerance;

  /// Susceptibility to mold pressure, from 0 to 1.
  final double moldSusceptibility;

  /// Abstract in-game seed price category.
  final String priceTier;

  /// Compliance review status.
  final StrainReviewStatus status;

  /// Human-readable review rationale for content maintainers.
  final String reviewNote;

  /// Serializes the definition for deterministic isolate configuration.
  Map<String, Object?> toJson() => {
    'id': id,
    'nameKey': nameKey,
    'type': type.name,
    'floweringDays': floweringDays,
    'vegRecommendedDays': vegRecommendedDays,
    'yieldFactor': yieldFactor,
    'potencyFactor': potencyFactor,
    'terpeneProfile': Map<String, double>.from(terpeneProfile),
    'heightFactor': heightFactor,
    'stressTolerance': stressTolerance,
    'moldSusceptibility': moldSusceptibility,
    'priceTier': priceTier,
    'status': status.name,
    'reviewNote': reviewNote,
  };

  /// Parses and validates a catalog record.
  factory StrainDef.fromJson(Map<String, Object?> json) {
    final type = _enumValue(StrainType.values, json['type'], 'type');
    final status = _enumValue(
      StrainReviewStatus.values,
      json['status'],
      'status',
    );
    final profileValue = json['terpeneProfile'];
    if (profileValue is! Map) {
      throw const FormatException('Invalid terpeneProfile object.');
    }
    final profile = <String, double>{};
    for (final entry in profileValue.entries) {
      if (entry.key is! String ||
          (entry.key as String).isEmpty ||
          entry.value is! num ||
          !(entry.value as num).toDouble().isFinite ||
          (entry.value as num) < 0) {
        throw const FormatException('Invalid terpeneProfile entry.');
      }
      profile[entry.key as String] = (entry.value as num).toDouble();
    }
    final result = StrainDef(
      id: _string(json['id'], 'id'),
      nameKey: _string(json['nameKey'], 'nameKey'),
      type: type,
      floweringDays: _positiveInt(json['floweringDays'], 'floweringDays'),
      vegRecommendedDays: _positiveInt(
        json['vegRecommendedDays'],
        'vegRecommendedDays',
      ),
      yieldFactor: _positiveNumber(json['yieldFactor'], 'yieldFactor'),
      potencyFactor: _positiveNumber(json['potencyFactor'], 'potencyFactor'),
      terpeneProfile: profile,
      heightFactor: _positiveNumber(json['heightFactor'], 'heightFactor'),
      stressTolerance: _unitInterval(
        json['stressTolerance'],
        'stressTolerance',
      ),
      moldSusceptibility: _unitInterval(
        json['moldSusceptibility'],
        'moldSusceptibility',
      ),
      priceTier: _string(json['priceTier'], 'priceTier'),
      status: status,
      reviewNote: _string(json['reviewNote'], 'reviewNote'),
    );
    return result;
  }
}

T _enumValue<T extends Enum>(List<T> values, Object? raw, String field) {
  if (raw is! String) throw FormatException('Invalid $field.');
  return values.firstWhere(
    (value) => value.name == raw,
    orElse: () => throw FormatException('Unknown $field: $raw'),
  );
}

String _string(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid $field.');
  }
  return value;
}

int _positiveInt(Object? value, String field) {
  if (value is! int || value < 1) throw FormatException('Invalid $field.');
  return value;
}

double _positiveNumber(Object? value, String field) {
  if (value is! num || !value.toDouble().isFinite || value <= 0) {
    throw FormatException('Invalid $field.');
  }
  return value.toDouble();
}

double _unitInterval(Object? value, String field) {
  if (value is! num || !value.toDouble().isFinite || value < 0 || value > 1) {
    throw FormatException('Invalid $field.');
  }
  return value.toDouble();
}
