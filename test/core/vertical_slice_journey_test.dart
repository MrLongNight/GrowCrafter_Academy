import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/shop_service.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/plant_actions.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

final _now = DateTime.utc(2026, 12, 31, 1);

ShopCatalog _catalog() => ShopCatalog.fromJson({
  'schemaVersion': ShopCatalog.schemaVersion,
  'items': [
    {
      'id': 'grow_tent',
      'categoryId': 'climate_tent',
      'nameKey': 'test_tent',
      'basePrice': 90,
      'starterSetup': false,
      'specs': {'plantSlots': 3},
    },
    {
      'id': 'fabric_pot',
      'categoryId': 'climate_tent',
      'nameKey': 'test_pot',
      'basePrice': 12,
      'starterSetup': false,
      'specs': {'quantity': 1},
    },
    {
      'id': 'pruning_scissors',
      'categoryId': 'post_harvest',
      'nameKey': 'test_shears',
      'basePrice': 8,
      'starterSetup': false,
      'specs': <String, dynamic>{},
    },
    {
      'id': 'amber_drift_seed_pack',
      'categoryId': 'genetics',
      'nameKey': 'test_seed',
      'basePrice': 15,
      'starterSetup': false,
      'specs': {'packCount': 1},
    },
  ],
});

GameState _initialState() {
  final json = GameState.initial(nowUtc: _now, rng: SeededRng(73)).toJson();
  json['unlocks'] = <String, Object?>{
    'courseProgress': <String, Object?>{'T1': 'completed'},
    'categories': <Object?>[
      'climate_tent',
      'genetics',
      'post_harvest',
      'harvest',
    ],
  };
  return GameState.fromJson(json);
}

GameState _buyAndEquip(GameState state, ShopCatalog catalog, String id) {
  final purchase = ShopService.purchase(
    itemId: id,
    catalog: catalog,
    state: state,
    atUtc: _now,
  );
  expect(purchase, isA<ShopPurchaseApplied>());
  final purchased = (purchase as ShopPurchaseApplied).state;
  final equipped = ShopService.equipItem(
    itemId: id,
    catalog: catalog,
    state: purchased,
  );
  expect(equipped, isA<ShopEquipApplied>());
  return (equipped as ShopEquipApplied).state;
}

HarvestResult _harvestResult() => const HarvestResult(
  wetWeightGrams: 200,
  dryWeightGrams: 44,
  qualityFactor: 0.8,
  lightEnergyFactor: 1,
  careYieldFactor: 1,
  stressFactor: 1,
  potSizeFactor: 1,
  plantDensityFactor: 1,
  ripenessYieldFactor: 1,
);

void main() {
  test('T1 unlock through purchase, grow, harvest and post-harvest save', () {
    final catalog = _catalog();
    var state = _initialState();

    state = _buyAndEquip(state, catalog, 'grow_tent');
    state = _buyAndEquip(state, catalog, 'fabric_pot');
    state = _buyAndEquip(state, catalog, 'pruning_scissors');

    final seedPurchase = ShopService.purchase(
      itemId: 'amber_drift_seed_pack',
      catalog: catalog,
      state: state,
      atUtc: _now,
    );
    expect(seedPurchase, isA<ShopPurchaseApplied>());
    state = (seedPurchase as ShopPurchaseApplied).state;
    expect(state.wallet.coins, 375);

    final strain = StrainDef(
      id: 'amber_drift',
      nameKey: 'strain_amber_drift',
      type: StrainType.feminized,
      floweringDays: 56,
      vegRecommendedDays: 21,
      yieldFactor: 1,
      potencyFactor: 1,
      terpeneProfile: const {'citrus': 0.5},
      heightFactor: 1,
      stressTolerance: 0.5,
      moldSusceptibility: 0.2,
      priceTier: 'standard',
      status: StrainReviewStatus.approved,
      reviewNote: 'Approved test fixture.',
    );
    final context = ActionContext(realNowUtc: _now, utcOffset: Duration.zero);
    final planted = PlantActions.plantSeed(
      state: state,
      context: context,
      actionId: 'journey-plant',
      slot: 0,
      seedId: 'amber_drift_seed_pack',
      strain: strain,
      potSizeLiters: 11,
      substrate: SubstrateType.light,
    );
    expect(planted.status, ActionStatus.success);
    state = planted.state;
    expect(state.plants, hasLength(1));
    expect(state.inventory, isEmpty);

    final ripePlant = state.plants.single.copyWith(stage: PlantStage.ripe);
    state = state.copyWith(plants: [ripePlant]);
    final harvested = PlantActions.harvest(
      state: state,
      context: context,
      actionId: 'journey-harvest',
      plantId: ripePlant.id,
    );
    expect(harvested.status, ActionStatus.success);
    state = harvested.state;
    expect(state.plants, isEmpty);
    expect(state.harvests, hasLength(1));

    final drying =
        HarvestProcess.start(
          id: 'journey-harvest',
          plantId: ripePlant.id,
          strainId: strain.id,
          harvestedAtUtc: _now,
          harvest: _harvestResult(),
        ).advanceDrying(
          elapsed: const Duration(days: 10),
          temperatureCelsius: 20,
          relativeHumidityPercent: 60,
        );
    expect(drying.stage, HarvestProcessStage.readyForCuring);

    final curing = drying.startCuring().advanceCuring(
      elapsed: const Duration(days: 14),
      roomHumidityPercent: 60,
    );
    final completed = curing.finishCuring().complete();
    expect(completed.stage, HarvestProcessStage.completed);

    final saved = state.copyWith(
      harvests: [...state.harvests, completed.toJson()],
    );
    final restored = GameState.fromJson(saved.toJson());
    final restoredProcess = HarvestProcess.fromJson(
      restored.harvests.last! as Map<String, Object?>,
    );
    expect(restored.wallet.coins, state.wallet.coins);
    expect(restored.wallet.ledger, hasLength(4));
    expect(restored.journal, hasLength(2));
    expect(restoredProcess.stage, HarvestProcessStage.completed);

    final spoiled =
        HarvestProcess.start(
          id: 'journey-spoiled',
          plantId: 'plant-spoiled',
          strainId: strain.id,
          harvestedAtUtc: _now,
          harvest: _harvestResult(),
        ).advanceDrying(
          elapsed: const Duration(days: 4),
          temperatureCelsius: 20,
          relativeHumidityPercent: 75,
        );
    expect(spoiled.stage, HarvestProcessStage.spoiled);
    final disposed = spoiled.disposeSpoiled();
    expect(disposed.stage, HarvestProcessStage.disposed);
    final disposedSave = GameState.fromJson(
      state.copyWith(harvests: [disposed.toJson()]).toJson(),
    );
    expect(
      HarvestProcess.fromJson(
        disposedSave.harvests.single! as Map<String, Object?>,
      ).stage,
      HarvestProcessStage.disposed,
    );
  });
}
