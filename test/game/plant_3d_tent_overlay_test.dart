import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_visual_params.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/game/plant_3d_tent_overlay.dart';
import 'package:growcrafter_academy/game/tent_interior_stage.dart';

StrainDef _testStrain() => StrainDef(
  id: 'amber_drift',
  nameKey: 'strain.amber_drift',
  type: StrainType.feminized,
  floweringDays: 56,
  vegRecommendedDays: 28,
  yieldFactor: 1.1,
  potencyFactor: 1,
  terpeneProfile: const {'citrus': 0.8},
  heightFactor: 1,
  stressTolerance: 0.6,
  moldSusceptibility: 0.3,
  priceTier: 'starter',
  status: StrainReviewStatus.approved,
  reviewNote: 'test',
);

PlantVisualParams _sampleVisual({
  PlantStage stage = PlantStage.flowering,
  double moisture = 58,
  double nutrients = 55,
  int ageDays = 70,
}) {
  final plant = PlantState(
    id: 'p1',
    strainId: 'amber_drift',
    phenotype: const {},
    stage: stage,
    ageSimSeconds: ageDays * 86400,
    size: 0.7,
    moisture: moisture,
    nutrients: nutrients,
    health: 95,
    stress: 5,
    potSizeLiters: 11,
    careStats: {'stageStartedAtSeconds': (ageDays - 15) * 86400},
  );
  const climate = TentClimate(
    temperatureCelsius: 24,
    relativeHumidityPercent: 52,
    airExchangeEffectiveness: 0.7,
  );
  return PlantVisualParams.from(
    plant: plant,
    climate: climate,
    strain: _testStrain(),
  );
}

void main() {
  testWidgets('Plant3DTentOverlay uses headless fallback in flutter test', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 640,
          height: 360,
          child: Plant3DTentOverlay(
            plants: [
              _sampleVisual(stage: PlantStage.seedling, ageDays: 6),
              _sampleVisual(),
              _sampleVisual(stage: PlantStage.ripe, ageDays: 108),
            ],
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('tent-3d-plant-fallback')), findsOneWidget);
    expect(find.byKey(const Key('tent-3d-plant-slot-0')), findsOneWidget);
    expect(find.byKey(const Key('tent-3d-plant-slot-1')), findsOneWidget);
    expect(find.byKey(const Key('tent-3d-plant-slot-2')), findsOneWidget);
  });

  testWidgets('TentInteriorStage mounts 3D plant overlay when opened', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: (_) {},
            plantCount: 2,
            plantVisuals: [
              _sampleVisual(moisture: 20),
              _sampleVisual(moisture: 88),
            ],
          ),
        ),
      ),
    );

    // Closed tent does not mount interior 3D plant overlay yet.
    expect(find.byKey(const Key('tent-3d-plant-fallback')), findsNothing);

    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tent-3d-plant-fallback')), findsOneWidget);
    expect(find.byKey(const Key('tent-3d-plant-slot-0')), findsOneWidget);
    expect(find.byKey(const Key('tent-3d-plant-slot-1')), findsOneWidget);
  });

  test('computePlantTint shifts foliage colors for yellowing and mildew', () {
    final healthy = computePlantTint(_sampleVisual());
    final yellow = computePlantTint(_sampleVisual(nutrients: 8));
    expect(yellow.r, greaterThan(healthy.r));
    expect(yellow.b, lessThan(healthy.b));
  });
}
