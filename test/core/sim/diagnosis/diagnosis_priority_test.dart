import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  group('Diagnosis symptom prioritization', () {
    test(
      'orders combined heat, dryness, and nutrient stress by confidence',
      () {
        final findings = Diagnosis.forPlant(
          _plant(moisture: 20, nutrients: 10),
          _climate(temperature: 32, humidity: 20),
        );

        expect(findings.map((finding) => finding.symptom).toList(), [
          PlantSymptom.droopy,
          PlantSymptom.yellowLowerLeaves,
          PlantSymptom.curledUp,
          PlantSymptom.crispyTips,
        ]);
        expect(findings.map((finding) => finding.confidence).toList(), [
          0.86,
          0.82,
          0.8,
          0.65,
        ]);
      },
    );

    test('returns the same priority order for identical input', () {
      final plant = _plant(moisture: 20, nutrients: 10);
      final climate = _climate(temperature: 32, humidity: 20);

      final first = Diagnosis.forPlant(plant, climate);
      final second = Diagnosis.forPlant(plant, climate);

      expect(
        second.map((finding) => finding.symptom).toList(),
        first.map((finding) => finding.symptom).toList(),
      );
      expect(
        second.map((finding) => finding.learnLinkId).toList(),
        first.map((finding) => finding.learnLinkId).toList(),
      );
    });

    test('includes mold symptom alongside other stress findings', () {
      final findings = Diagnosis.forPlant(
        _plant(moisture: 20, nutrients: 10, stage: PlantStage.flowering),
        _climate(temperature: 32, humidity: 85, airExchange: 0.2),
      );

      expect(
        findings.map((finding) => finding.symptom),
        contains(PlantSymptom.whiteFuzz),
      );
      expect(findings.first.symptom, PlantSymptom.droopy);
    });
  });
}

PlantState _plant({
  double moisture = 60,
  double nutrients = 60,
  PlantStage stage = PlantStage.vegetative,
}) => PlantState(
  id: 'diagnosis-test',
  strainId: 'test-strain',
  phenotype: const {},
  stage: stage,
  ageSimSeconds: 3600,
  size: 0.5,
  moisture: moisture,
  nutrients: nutrients,
  health: 90,
  stress: 10,
  potSizeLiters: 10,
  careStats: const {},
);

TentClimate _climate({
  double temperature = 24,
  double humidity = 50,
  double airExchange = 0.8,
}) => TentClimate(
  temperatureCelsius: temperature,
  relativeHumidityPercent: humidity,
  airExchangeEffectiveness: airExchange,
);
