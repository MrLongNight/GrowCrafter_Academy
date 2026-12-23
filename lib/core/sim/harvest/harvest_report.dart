import 'dart:math' as math;

import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';
import 'package:growcrafter_academy/core/sim/harvest/quality_breakdown.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

export 'package:growcrafter_academy/core/sim/harvest/quality_breakdown.dart';

/// One targeted lesson recommendation with its triggering reason.
final class HarvestLearningRecommendation {
  //// Creates a recommendation with a stable content link and reason key.
  const HarvestLearningRecommendation({
    required this.contentId,
    required this.reason,
  });

  /// Restores a recommendation from report JSON.
  factory HarvestLearningRecommendation.fromJson(Map<String, Object?> json) {
    final contentId = json['contentId'];
    final reason = json['reason'];
    if (contentId is! String ||
        contentId.trim().isEmpty ||
        reason is! String ||
        reason.trim().isEmpty) {
      throw const FormatException('Invalid harvest recommendation.');
    }
    return HarvestLearningRecommendation(contentId: contentId, reason: reason);
  }

  /// Stable learning-content identifier.
  final String contentId;

  /// Localizable reason key describing the trigger.
  final String reason;

  /// Serializes the stable learning link and its localizable reason key.
  Map<String, Object?> toJson() => {'contentId': contentId, 'reason': reason};
}

/// Immutable, explainable summary of a completed harvest.
final class HarvestReport {
  /// Restores a completed report from save JSON.
  factory HarvestReport.fromJson(Map<String, Object?> json) {
    final wet = _readPositiveNumber(json['wetWeightGrams'], 'wetWeightGrams');
    final dry = _readPositiveNumber(json['dryWeightGrams'], 'dryWeightGrams');
    final seconds = json['totalDurationSeconds'];
    final rawErrors = json['errors'];
    final rawRecommendations = json['recommendations'];
    if (seconds is! int ||
        seconds < 0 ||
        rawErrors is! List ||
        rawRecommendations is! List) {
      throw const FormatException('Invalid harvest report fields.');
    }
    final errors = rawErrors.whereType<String>().toList();
    if (errors.length != rawErrors.length) {
      throw const FormatException('Invalid harvest report errors.');
    }
    final recommendations = rawRecommendations.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid harvest recommendation entry.');
      }
      return HarvestLearningRecommendation.fromJson(
        Map<String, Object?>.from(item),
      );
    }).toList();
    final rawQuality = json['quality'];
    if (rawQuality is! Map) {
      throw const FormatException('Invalid harvest report quality.');
    }
    return HarvestReport._(
      wetWeightGrams: wet,
      dryWeightGrams: dry,
      totalDuration: Duration(seconds: seconds),
      quality: QualityBreakdown.fromJson(Map<String, Object?>.from(rawQuality)),
      errors: List.unmodifiable(errors),
      recommendations: List.unmodifiable(recommendations),
    );
  }

  //// Builds a report from quality components and the harvest calculation.
  factory HarvestReport.create({
    required HarvestResult harvest,
    required QualityBreakdown quality,
    required Duration totalDuration,
    List<HarvestIssue> issues = const [],
    List<String> errors = const [],
  }) {
    if (totalDuration.isNegative) {
      throw ArgumentError.value(totalDuration, 'totalDuration');
    }
    final recommendations = <HarvestLearningRecommendation>[];
    final seen = <String>{};
    void add(String id, String reason) {
      if (seen.add(id)) {
        recommendations.add(
          HarvestLearningRecommendation(contentId: id, reason: reason),
        );
      }
    }

    final weakestFirst = quality.components.entries.toList()
      ..sort((left, right) => left.value.compareTo(right.value));
    for (final entry in weakestFirst) {
      if (entry.value < harvestScoreRecommendationThreshold) {
        add(_contentIdFor(entry.key), 'weak_${entry.key.name}');
      }
    }
    for (final issue in issues) {
      final id = _issueRecommendations[issue];
      if (id != null) add(id, 'issue_${issue.name}');
    }
    return HarvestReport._(
      wetWeightGrams: harvest.wetWeightGrams,
      dryWeightGrams: harvest.dryWeightGrams,
      totalDuration: totalDuration,
      quality: quality,
      errors: List.unmodifiable(errors),
      recommendations: List.unmodifiable(recommendations),
    );
  }

  /// Builds the final report from the persisted grow and post-harvest data.
  factory HarvestReport.fromProcess({
    required HarvestProcess process,
    required PlantState plant,
    required StrainDef strain,
    required double ripeness,
  }) {
    if (process.stage != HarvestProcessStage.stored ||
        process.curing == null ||
        process.plantId != plant.id ||
        process.strainId != strain.id ||
        strain.status != StrainReviewStatus.approved ||
        !ripeness.isFinite ||
        ripeness < 0 ||
        ripeness > 1) {
      throw ArgumentError('Harvest report inputs are inconsistent.');
    }
    final phenotype = Phenotype.fromJson(plant.phenotype);
    final genetics =
        ((phenotype.yieldFactor / strain.yieldFactor +
                    phenotype.potencyFactor / strain.potencyFactor) /
                2)
            .clamp(0, 1)
            .toDouble();
    final careHistory = HarvestCareHistory.fromPlantState(plant);
    final care = careHistory.optimalCareFraction;
    final maximumDeviation = math.max(
      harvestOptimalRipeness,
      1 - harvestOptimalRipeness,
    );
    final timing =
        (1 - (ripeness - harvestOptimalRipeness).abs() / maximumDeviation)
            .clamp(0, 1)
            .toDouble();
    final dryCure = process.curing!.qualityFactor;
    final rawCleanliness = plant.careStats['cleanlinessScore'];
    final cleanliness =
        rawCleanliness is num && rawCleanliness.toDouble().isFinite
        ? rawCleanliness.toDouble().clamp(0, 1).toDouble()
        : harvestUnknownCleanlinessScore;
    final equipment = process.harvest.lightEnergyFactor.clamp(0, 1).toDouble();
    final quality = QualityBreakdown(
      genetics: genetics,
      care: care,
      harvestTiming: timing,
      dryCure: dryCure,
      cleanliness: cleanliness,
      equipment: equipment,
    );
    final issues = <HarvestIssue>[];
    if (process.drying.moldRisk) issues.add(HarvestIssue.humidDrying);
    if (process.drying.elapsedSeconds > 0 &&
        process.drying.effectiveSeconds / process.drying.elapsedSeconds >
            1.15) {
      issues.add(HarvestIssue.fastDrying);
    }
    if (process.curing!.highHumiditySeconds > 0) {
      issues.add(HarvestIssue.humidCuring);
    }
    if (careHistory.totalSecondsByStage.isNotEmpty &&
        care < harvestScoreRecommendationThreshold) {
      issues.add(HarvestIssue.poorCare);
    }
    if (plant.stress >= harvestHighStressIssueThreshold) {
      issues.add(HarvestIssue.highStress);
    }
    if (ripeness < harvestOptimalRipeness) {
      issues.add(HarvestIssue.earlyHarvest);
    } else if (ripeness > harvestOptimalRipeness) {
      issues.add(HarvestIssue.lateHarvest);
    }
    if (cleanliness < harvestScoreRecommendationThreshold) {
      issues.add(HarvestIssue.cleanliness);
    }
    final result = process.harvest;
    final completedHarvest = HarvestResult(
      wetWeightGrams: result.wetWeightGrams,
      dryWeightGrams: process.curing!.dryWeightGrams,
      qualityFactor: dryCure,
      lightEnergyFactor: result.lightEnergyFactor,
      careYieldFactor: result.careYieldFactor,
      stressFactor: result.stressFactor,
      potSizeFactor: result.potSizeFactor,
      plantDensityFactor: result.plantDensityFactor,
      ripenessYieldFactor: result.ripenessYieldFactor,
    );
    final totalSeconds =
        plant.ageSimSeconds +
        process.drying.elapsedSeconds +
        process.curing!.elapsedSeconds;
    return HarvestReport.create(
      harvest: completedHarvest,
      quality: quality,
      totalDuration: Duration(seconds: totalSeconds),
      issues: issues,
      errors: issues.map((issue) => issue.name).toList(),
    );
  }

  const HarvestReport._({
    required this.wetWeightGrams,
    required this.dryWeightGrams,
    required this.totalDuration,
    required this.quality,
    required this.errors,
    required this.recommendations,
  });

  static const Map<HarvestIssue, String> _issueRecommendations = {
    HarvestIssue.humidDrying: HarvestLearningIds.dryCure,
    HarvestIssue.fastDrying: HarvestLearningIds.dryCure,
    HarvestIssue.humidCuring: HarvestLearningIds.dryCure,
    HarvestIssue.poorCare: HarvestLearningIds.care,
    HarvestIssue.highStress: HarvestLearningIds.care,
    HarvestIssue.earlyHarvest: HarvestLearningIds.harvestTiming,
    HarvestIssue.lateHarvest: HarvestLearningIds.harvestTiming,
    HarvestIssue.cleanliness: HarvestLearningIds.cleanliness,
  };

  static String _contentIdFor(HarvestQualityComponent component) =>
      switch (component) {
        HarvestQualityComponent.genetics => HarvestLearningIds.genetics,
        HarvestQualityComponent.care => HarvestLearningIds.care,
        HarvestQualityComponent.harvestTiming =>
          HarvestLearningIds.harvestTiming,
        HarvestQualityComponent.dryCure => HarvestLearningIds.dryCure,
        HarvestQualityComponent.cleanliness => HarvestLearningIds.cleanliness,
        HarvestQualityComponent.equipment => HarvestLearningIds.equipment,
      };

  /// Estimated wet harvest mass in grams.
  final double wetWeightGrams;

  /// Estimated dry harvest mass in grams.
  final double dryWeightGrams;

  /// Total simulated time from grow start through curing.
  final Duration totalDuration;

  /// Component-level quality breakdown.
  final QualityBreakdown quality;

  /// Stable issue keys collected during the grow.
  final List<String> errors;

  /// Deduplicated lesson links, weakest components first.
  final List<HarvestLearningRecommendation> recommendations;

  /// Serializes the completed harvest report.
  Map<String, Object?> toJson() => <String, Object?>{
    'wetWeightGrams': wetWeightGrams,
    'dryWeightGrams': dryWeightGrams,
    'totalDurationSeconds': totalDuration.inSeconds,
    'quality': quality.toJson(),
    'errors': errors.toList(),
    'recommendations': recommendations.map((item) => item.toJson()).toList(),
  };

  /// Final score from 0 to 100.
  int get score => quality.score;

  /// Final rating from one to five stars.
  int get stars => quality.stars;
}

double _readPositiveNumber(Object? value, String field) {
  if (value is! num || !value.toDouble().isFinite || value <= 0) {
    throw FormatException('Invalid harvest report.$field.');
  }
  return value.toDouble();
}
