import 'package:growcrafter_academy/core/config/diagnosis_config.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Visible symptoms available to the diagnostic presentation layer.
enum PlantSymptom {
  /// Leaves appear limp or downward-facing.
  droopy,

  /// Leaf tips appear dry or damaged.
  crispyTips,

  /// Lower leaves show yellowing.
  yellowLowerLeaves,

  /// Leaves curl upward under environmental stress.
  curledUp,

  /// A white fuzzy surface pattern is visible.
  whiteFuzz,
}

/// One symptom with confidence and an optional learning-content reference.
final class DiagnosisFinding {
  /// Creates a diagnosis finding.
  const DiagnosisFinding({
    required this.symptom,
    required this.confidence,
    this.learnLinkId,
  });

  /// Visible symptom identifier.
  final PlantSymptom symptom;

  /// Confidence score from 0 to 1.
  final double confidence;

  /// Optional learning-content identifier.
  final String? learnLinkId;
}

/// Deterministic symptom scoring; never returns prose or a single assumed cause.
abstract final class Diagnosis {
  /// Returns visible symptoms for [plant] under the current [climate].
  static List<DiagnosisFinding> forPlant(
    PlantState plant,
    TentClimate climate,
  ) {
    final findings = <DiagnosisFinding>[];
    if (plant.moisture < diagnosisDryMoistureThreshold ||
        plant.moisture > diagnosisWetMoistureThreshold) {
      findings.add(
        DiagnosisFinding(
          symptom: PlantSymptom.droopy,
          confidence: 0.86,
          learnLinkId: 'plant-care-watering',
        ),
      );
    }
    if (plant.nutrients < diagnosisLowNutrientThreshold) {
      findings.add(
        const DiagnosisFinding(
          symptom: PlantSymptom.yellowLowerLeaves,
          confidence: 0.82,
          learnLinkId: 'plant-care-nutrients',
        ),
      );
    }
    if (plant.nutrients > diagnosisHighNutrientThreshold) {
      findings.add(
        const DiagnosisFinding(
          symptom: PlantSymptom.crispyTips,
          confidence: 0.78,
          learnLinkId: 'plant-care-nutrient-burn',
        ),
      );
    }
    if (climate.temperatureCelsius > diagnosisHeatThresholdCelsius) {
      findings.add(
        const DiagnosisFinding(
          symptom: PlantSymptom.curledUp,
          confidence: 0.8,
          learnLinkId: 'plant-care-heat',
        ),
      );
    }
    if (climate.relativeHumidityPercent < diagnosisDryAirThresholdPercent) {
      findings.add(
        const DiagnosisFinding(
          symptom: PlantSymptom.crispyTips,
          confidence: 0.65,
          learnLinkId: 'plant-care-climate',
        ),
      );
    }
    if (plant.stage == PlantStage.flowering &&
        climate.relativeHumidityPercent >
            diagnosisMoldHumidityThresholdPercent &&
        climate.airExchangeEffectiveness <
            diagnosisMoldAirExchangeThreshold) {
      findings.add(
        const DiagnosisFinding(
          symptom: PlantSymptom.whiteFuzz,
          confidence: 0.72,
          learnLinkId: 'plant-health-mold',
        ),
      );
    }
    findings.sort(
      (left, right) => right.confidence.compareTo(left.confidence),
    );
    return List<DiagnosisFinding>.unmodifiable(findings);
  }
}
