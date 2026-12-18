import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';

/// Legal-status band for dried material stored at the player's residence.
enum PossessionStatus {
  /// Total stored amount is at or below the legal limit.
  legal,

  /// More than the legal limit, up to and including the criminal threshold.
  administrativeOffense,

  /// More than the criminal threshold.
  criminal,
}

/// Validated dried harvest record; weight includes all dried plant material.
final class StoredHarvest {
  /// Creates one stored harvest record.
  factory StoredHarvest({
    required String id,
    required String strainId,
    required double dryWeightGrams,
  }) {
    if (id.trim().isEmpty ||
        strainId.trim().isEmpty ||
        !dryWeightGrams.isFinite ||
        dryWeightGrams <= 0) {
      throw ArgumentError('Invalid stored harvest.');
    }
    return StoredHarvest._(
      id: id,
      strainId: strainId,
      dryWeightGrams: dryWeightGrams,
    );
  }

  /// Restores a validated stored harvest record.
  factory StoredHarvest.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final strainId = json['strainId'];
    final weight = json['dryWeightGrams'];
    if (id is! String || strainId is! String || weight is! num) {
      throw const FormatException('Invalid stored harvest fields.');
    }
    final grams = weight.toDouble();
    if (id.trim().isEmpty ||
        strainId.trim().isEmpty ||
        !grams.isFinite ||
        grams <= 0) {
      throw const FormatException('Invalid stored harvest fields.');
    }
    return StoredHarvest(id: id, strainId: strainId, dryWeightGrams: grams);
  }

  const StoredHarvest._({
    required this.id,
    required this.strainId,
    required this.dryWeightGrams,
  });

  /// Stable harvest identifier.
  final String id;

  /// Fictional strain identifier.
  final String strainId;

  /// Dried material in grams, including dried leaves.
  final double dryWeightGrams;

  /// Returns a copy with a selected retained amount, or null when discarded.
  StoredHarvest? retain(double grams) {
    if (!grams.isFinite || grams < 0 || grams > dryWeightGrams) {
      throw ArgumentError.value(grams, 'grams');
    }
    if (grams == 0) return null;
    return StoredHarvest(id: id, strainId: strainId, dryWeightGrams: grams);
  }

  /// Serializes this stored harvest record.
  Map<String, Object?> toJson() => {
    'id': id,
    'strainId': strainId,
    'dryWeightGrams': dryWeightGrams,
  };
}

/// Possession status and total dried weight at the player's residence.
final class PossessionAssessment {
  /// Creates a possession assessment.
  const PossessionAssessment({
    required this.totalDryWeightGrams,
    required this.status,
  });

  /// Total stored dry weight, including leaves.
  final double totalDryWeightGrams;

  /// Current legal-status band.
  final PossessionStatus status;
}

/// Result of a player-confirmed surplus disposal.
final class SurplusDisposalResult {
  /// Creates a disposal result.
  const SurplusDisposalResult({
    required this.remainingHarvests,
    required this.disposedGrams,
    required this.remainingGrams,
    required this.event,
  });

  /// Updated harvest records after disposal.
  final List<StoredHarvest> remainingHarvests;

  /// Amount removed from storage.
  final double disposedGrams;

  /// Amount remaining in storage.
  final double remainingGrams;

  /// Event for the UI and learning layer.
  final SurplusDisposed? event;
}

/// Sums only harvest batches that have reached storage in the persisted game state.
/// In-progress drying/curing batches are deliberately excluded from possession.
double storedDryWeightFromSaveRecords(Iterable<Object?> records) {
  var total = 0.0;
  for (final raw in records) {
    if (raw is! Map ||
        (raw['stage'] != 'stored' && raw['stage'] != 'completed')) {
      continue;
    }
    final weight = raw['storedWeightGrams'] ?? raw['dryWeightGrams'];
    if (weight is num && weight.isFinite && weight > 0) {
      total += weight.toDouble();
    }
  }
  return total;
}

/// Assesses stored dried material against the centralized residence limits.
PossessionAssessment assessPossession(double totalDryWeightGrams) {
  if (!totalDryWeightGrams.isFinite || totalDryWeightGrams < 0) {
    throw ArgumentError.value(totalDryWeightGrams, 'totalDryWeightGrams');
  }
  final status = totalDryWeightGrams <= maximumResidencePossessionGrams
      ? PossessionStatus.legal
      : totalDryWeightGrams <= criminalResidencePossessionThresholdGrams
      ? PossessionStatus.administrativeOffense
      : PossessionStatus.criminal;
  return PossessionAssessment(
    totalDryWeightGrams: totalDryWeightGrams,
    status: status,
  );
}

/// Applies the player's per-harvest retention choices to reduce storage to
/// the legal maximum. Every harvest ID must have an explicit selected amount.
SurplusDisposalResult disposeSurplus({
  required List<StoredHarvest> harvests,
  required Map<String, double> gramsToKeepByHarvestId,
}) {
  final ids = harvests.map((harvest) => harvest.id).toSet();
  if (ids.length != harvests.length ||
      gramsToKeepByHarvestId.keys.toSet().difference(ids).isNotEmpty) {
    throw ArgumentError('Harvest IDs must be unique and match the selection.');
  }
  final total = harvests.fold<double>(
    0,
    (sum, harvest) => sum + harvest.dryWeightGrams,
  );
  if (total <= maximumResidencePossessionGrams) {
    return SurplusDisposalResult(
      remainingHarvests: List.unmodifiable(harvests),
      disposedGrams: 0,
      remainingGrams: total,
      event: null,
    );
  }
  if (gramsToKeepByHarvestId.keys.toSet().length != ids.length) {
    throw ArgumentError('Select the amount to keep for every harvest.');
  }
  final retained = <StoredHarvest>[];
  var remaining = 0.0;
  for (final harvest in harvests) {
    final keep = gramsToKeepByHarvestId[harvest.id]!;
    final item = harvest.retain(keep);
    if (item != null) retained.add(item);
    remaining += keep;
  }
  if (remaining > maximumResidencePossessionGrams) {
    throw StateError('Selected amount still exceeds the legal storage limit.');
  }
  final disposed = total - remaining;
  return SurplusDisposalResult(
    remainingHarvests: List.unmodifiable(retained),
    disposedGrams: disposed,
    remainingGrams: remaining,
    event: SurplusDisposed(disposedGrams: disposed, remainingGrams: remaining),
  );
}
