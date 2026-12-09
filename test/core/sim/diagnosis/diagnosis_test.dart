import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  PlantState plant({
    PlantStage stage = PlantStage.vegetative,
    double moisture = 55,
    double nutrients = 55,
  }) => PlantState(
    id: 'plant-1',
    strainId: 'fictional-1',
    phenotype: const {},
    stage: stage,
    ageSimSeconds: 1000,
    size: 0.5,
    moisture: moisture,
    nutrients: nutrients,
    health: 100,
    stress: 0,
    potSizeLiters: 10,
    careStats: const {},
  );

  const normalClimate = TentClimate(
    temperatureCelsius: 23,
    relativeHumidityPercent: 55,
    airExchangeEffectiveness: 0.8,
  );

  test('healthy plant produces no visible symptoms', () {
    expect(Diagnosis.forPlant(plant(), normalClimate), isEmpty);
  });

  test('under- and over-watering share an intentionally ambiguous symptom', () {
    final dry = Diagnosis.forPlant(
      plant(moisture: 10),
      normalClimate,
    );
    final waterlogged = Diagnosis.forPlant(
      plant(moisture: 99),
      normalClimate,
    );

    expect(dry.single.symptom, PlantSymptom.droopy);
    expect(waterlogged.single.symptom, PlantSymptom.droopy);
    expect(dry.single.confidence, waterlogged.single.confidence);
  });

  test('nutrient, heat and mold pressure map to visible symptoms', () {
    final hot = Diagnosis.forPlant(
      plant(nutrients: 99),
      const TentClimate(
        temperatureCelsius: 35,
        relativeHumidityPercent: 20,
        airExchangeEffectiveness: 0.8,
      ),
    );
    expect(hot.map((finding) => finding.symptom), contains(PlantSymptom.crispyTips));
    expect(hot.map((finding) => finding.symptom), contains(PlantSymptom.curledUp));
    expect(hot.map((finding) => finding.symptom), contains(PlantSymptom.yellowLowerLeaves), isFalse);

    final mold = Diagnosis.forPlant(
      plant(stage: PlantStage.flowering),
      const TentClimate(
        temperatureCelsius: 23,
        relativeHumidityPercent: 90,
        airExchangeEffectiveness: 0.1,
      ),
    );
    expect(mold.single.symptom, PlantSymptom.whiteFuzz);
  });

  test('findings are confidence ordered and immutable', () {
    final findings = Diagnosis.forPlant(
      plant(moisture: 10, nutrients: 99),
      const TentClimate(
        temperatureCelsius: 35,
        relativeHumidityPercent: 20,
        airExchangeEffectiveness: 0.1,
      ),
    );

    expect(
      findings.map((finding) => finding.confidence).toList(),
      orderedEquals(
        findings.map((finding) => finding.confidence).toList()..sort((a, b) => b.compareTo(a)),
      ),
    );
    expect(() => findings.clear(), throwsUnsupportedError);
  });
}
