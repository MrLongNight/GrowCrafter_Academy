import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// Simulation-ready genetics bridge for one Seedshop product (`D-065`).
final class SeedshopStrainEntry {
  /// Creates a validated Seedshop strain mapping entry.
  const SeedshopStrainEntry({
    required this.productId,
    required this.strainId,
    required this.unitType,
    required this.mvpPlayable,
    required this.lockedReason,
    required this.strainType,
    required this.floweringDays,
    required this.vegRecommendedDays,
    required this.yieldFactor,
    required this.potencyFactor,
    required this.heightFactor,
    required this.stressTolerance,
    required this.moldSusceptibility,
    required this.germinationRateMin,
    required this.germinationRateMax,
    required this.reviewStatus,
    required this.reviewNote,
  });

  /// Parses one entry from `game_assets/runtime/data/seedshop_strain_mapping.json`.
  factory SeedshopStrainEntry.fromJson(Map<String, Object?> json) {
    final productId = _requiredText(json, 'product_id');
    final strainId = _requiredText(json, 'strain_id');
    final unitType = _requiredText(json, 'unit_type');
    if (unitType != 'seeds' && unitType != 'clone') {
      throw FormatException('Unsupported seedshop unit_type: $unitType.');
    }
    final mvpPlayable = json['mvp_playable'];
    final lockedReason = json['locked_reason'];
    final strainType = _parseStrainType(_requiredText(json, 'strain_type'));
    final floweringDays = json['flowering_days'];
    final vegDays = json['veg_recommended_days'];
    final yieldFactor = _requiredDouble(json, 'yield_factor');
    final potencyFactor = _requiredDouble(json, 'potency_factor');
    final heightFactor = _requiredDouble(json, 'height_factor');
    final stressTolerance = _requiredDouble(json, 'stress_tolerance');
    final moldSusceptibility = _requiredDouble(json, 'mold_susceptibility');
    final germMin = _optionalDouble(json, 'germination_rate_min');
    final germMax = _optionalDouble(json, 'germination_rate_max');
    final reviewStatus = _requiredText(json, 'review_status');
    final reviewNote = _requiredText(json, 'review_note');
    if (mvpPlayable is! bool ||
        (lockedReason != null && lockedReason is! String) ||
        floweringDays is! int ||
        floweringDays <= 0 ||
        vegDays is! int ||
        vegDays <= 0) {
      throw FormatException('Invalid seedshop strain mapping for $productId.');
    }
    if (germMin != null && germMax != null && germMin > germMax) {
      throw FormatException('Invalid germination bounds for $productId.');
    }
    return SeedshopStrainEntry(
      productId: productId,
      strainId: strainId,
      unitType: unitType,
      mvpPlayable: mvpPlayable,
      lockedReason: lockedReason as String?,
      strainType: strainType,
      floweringDays: floweringDays,
      vegRecommendedDays: vegDays,
      yieldFactor: yieldFactor,
      potencyFactor: potencyFactor,
      heightFactor: heightFactor,
      stressTolerance: stressTolerance,
      moldSusceptibility: moldSusceptibility,
      germinationRateMin: germMin,
      germinationRateMax: germMax,
      reviewStatus: reviewStatus,
      reviewNote: reviewNote,
    );
  }

  /// Stable Seedshop product identifier.
  final String productId;

  /// Stable simulation strain identifier.
  final String strainId;

  /// Either `seeds` or `clone`.
  final String unitType;

  /// Whether this entry may be planted in MVP v1.0.
  final bool mvpPlayable;

  /// Optional reason explaining why this entry is locked in MVP v1.0.
  final String? lockedReason;

  /// Mapped simulation strain type.
  final StrainType strainType;

  /// Flowering duration in simulation days.
  final int floweringDays;

  /// Recommended vegetative duration in simulation days.
  final int vegRecommendedDays;

  /// Harvest yield factor.
  final double yieldFactor;

  /// Potency factor.
  final double potencyFactor;

  /// Height factor.
  final double heightFactor;

  /// Environmental stress tolerance (`0..1`).
  final double stressTolerance;

  /// Mold susceptibility (`0..1`).
  final double moldSusceptibility;

  /// Lower germination probability bound (null for clones).
  final double? germinationRateMin;

  /// Upper germination probability bound (null for clones).
  final double? germinationRateMax;

  /// Editorial review status string.
  final String reviewStatus;

  /// Editorial review note.
  final String reviewNote;

  /// Whether this offer is a clone (always locked in MVP per `D-065`).
  bool get isClone => unitType == 'clone';

  /// Converts a playable seed entry into a simulation [StrainDef].
  ///
  /// Clones and non-playable seeds (such as regular seeds) are rejected.
  StrainDef toStrainDef({int tier = 1}) {
    if (isClone || !mvpPlayable || strainType == StrainType.regular) {
      throw StateError(
        'Product $productId is not playable as an MVP seed strain.',
      );
    }
    return StrainDef(
      id: strainId,
      nameKey: 'seedshop_strain_$productId',
      type: strainType,
      floweringDays: floweringDays,
      vegRecommendedDays: vegRecommendedDays,
      yieldFactor: yieldFactor,
      potencyFactor: potencyFactor,
      terpeneProfile: const {'balanced': 1.0},
      heightFactor: heightFactor,
      stressTolerance: stressTolerance,
      moldSusceptibility: moldSusceptibility,
      priceTier: 'tier_$tier',
      status: StrainReviewStatus.approved,
      reviewNote: reviewNote,
    );
  }
}

/// Versioned Seedshop-to-simulation genetics bridge (`game_assets/runtime/data/seedshop_strain_mapping.json`).
final class SeedshopStrainMapping {
  /// Parses and validates `game_assets/runtime/data/seedshop_strain_mapping.json`.
  factory SeedshopStrainMapping.fromJson(Map<String, Object?> json) {
    final schemaVersion = _requiredText(json, 'schema_version');
    if (schemaVersion != '1.0.0') {
      throw FormatException(
        'Unsupported seedshop strain mapping schema version: $schemaVersion.',
      );
    }
    final rawEntries = json['entries'];
    if (rawEntries is! List || rawEntries.isEmpty) {
      throw const FormatException('Seedshop mapping must contain entries.');
    }
    final byProductId = <String, SeedshopStrainEntry>{};
    final byStrainId = <String, SeedshopStrainEntry>{};
    for (final raw in rawEntries) {
      final entry = SeedshopStrainEntry.fromJson(
        readJsonObject(raw, 'seedshop strain mapping entry'),
      );
      if (byProductId.containsKey(entry.productId) ||
          byStrainId.containsKey(entry.strainId)) {
        throw FormatException(
          'Duplicate seedshop strain mapping: ${entry.productId}.',
        );
      }
      byProductId[entry.productId] = entry;
      byStrainId[entry.strainId] = entry;
    }
    return SeedshopStrainMapping._(
      schemaVersion: schemaVersion,
      byProductId: byProductId,
      byStrainId: byStrainId,
    );
  }

  SeedshopStrainMapping._({
    required this.schemaVersion,
    required Map<String, SeedshopStrainEntry> byProductId,
    required Map<String, SeedshopStrainEntry> byStrainId,
  }) : _byProductId = Map<String, SeedshopStrainEntry>.unmodifiable(
         byProductId,
       ),
       _byStrainId = Map<String, SeedshopStrainEntry>.unmodifiable(byStrainId);

  /// Document schema version.
  final String schemaVersion;

  final Map<String, SeedshopStrainEntry> _byProductId;
  final Map<String, SeedshopStrainEntry> _byStrainId;

  /// All mapped entries.
  Iterable<SeedshopStrainEntry> get entries => _byProductId.values;

  /// Looks up a mapping entry by Seedshop product ID.
  SeedshopStrainEntry? entryForProduct(String productId) =>
      _byProductId[productId];

  /// Looks up a mapping entry by simulation strain ID.
  SeedshopStrainEntry? entryForStrain(String strainId) => _byStrainId[strainId];

  /// Builds a simulation strain lookup map for all playable MVP seeds.
  Map<String, StrainDef> playableStrains(ProductCatalog catalog) {
    final result = <String, StrainDef>{};
    for (final entry in _byProductId.values) {
      if (entry.isClone || !entry.mvpPlayable) continue;
      final product = catalog.productById(entry.productId);
      final strain = entry.toStrainDef(tier: product?.tier ?? 1);
      result[strain.id] = strain;
    }
    return Map<String, StrainDef>.unmodifiable(result);
  }

  /// Validates 1:1 coverage and clone-lock invariants (`D-065`) against [catalog].
  List<String> validateAgainstCatalog(ProductCatalog catalog) {
    final errors = <String>[];
    final catalogIds = catalog.products.map((p) => p.id).toSet();
    for (final product in catalog.products) {
      final entry = _byProductId[product.id];
      if (entry == null) {
        errors.add('Missing seedshop strain mapping for: ${product.id}.');
        continue;
      }
      if (product.unitType != entry.unitType) {
        errors.add('unit_type mismatch for seedshop product: ${product.id}.');
      }
      if (entry.isClone && entry.mvpPlayable) {
        errors.add('Clone product ${product.id} must not be mvp_playable.');
      }
    }
    for (final id in _byProductId.keys) {
      if (!catalogIds.contains(id)) {
        errors.add('Seedshop mapping references unknown product: $id.');
      }
    }
    return List<String>.unmodifiable(errors);
  }
}

StrainType _parseStrainType(String value) => switch (value) {
  'regular' => StrainType.regular,
  'feminized' => StrainType.feminized,
  'auto' => StrainType.auto,
  _ => throw FormatException('Unknown strain_type: $value.'),
};

String _requiredText(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing required string field: $key.');
  }
  return value;
}

double _requiredDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! num || !value.isFinite) {
    throw FormatException('Invalid numeric field: $key.');
  }
  return value.toDouble();
}

double? _optionalDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! num || !value.isFinite) {
    throw FormatException('Invalid numeric field: $key.');
  }
  return value.toDouble();
}
