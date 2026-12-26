import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/growshop_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_service.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/player_actions.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';

Map<String, Object?> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  late AcademySkillTree tree;
  late ProductCatalog growCatalog;
  late ProductCatalog seedCatalog;
  late GrowshopEquipmentMapping equipMapping;
  late StarterSetupConfig starterSetup;
  late SeedshopStrainMapping strainMapping;
  late GrowshopService growshop;
  late SeedshopService seedshop;

  setUpAll(() {
    tree = AcademySkillTree.fromJson(
      _readJson('game_assets/runtime/data/skill_tree.json'),
    );
    growCatalog = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/growshop_catalog.json'),
    );
    seedCatalog = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/seedshop_catalog.json'),
    );
    equipMapping = GrowshopEquipmentMapping.fromJson(
      _readJson('game_assets/runtime/data/growshop_equipment_mapping.json'),
    );
    starterSetup = StarterSetupConfig.fromJson(
      _readJson('game_assets/runtime/data/starter_setup.json'),
    );
    strainMapping = SeedshopStrainMapping.fromJson(
      _readJson('game_assets/runtime/data/seedshop_strain_mapping.json'),
    );
    growshop = GrowshopService(catalog: growCatalog, mapping: equipMapping);
    seedshop = SeedshopService(catalog: seedCatalog, mapping: strainMapping);
  });

  test('all real GPT-01 and GPT-02 mappings validate 1:1 against catalogs', () {
    expect(equipMapping.validateAgainstCatalog(growCatalog), isEmpty);
    expect(starterSetup.validateAgainstCatalog(growCatalog), isEmpty);
    expect(strainMapping.validateAgainstCatalog(seedCatalog), isEmpty);
    expect(starterSetup.totalCostCoins, 317);
    expect(growshop.mvpProducts, hasLength(64));

    final playableStrains = strainMapping.playableStrains(seedCatalog);
    expect(playableStrains, hasLength(17));
    expect(strainMapping.entryForStrain('seedshop_seed_t1_01'), isNotNull);
  });

  test(
    'starter setup leaves enough coins for the first playable seed pack',
    () {
      final now = DateTime.utc(2026, 12, 16, 10);
      var state = GameState.initial(nowUtc: now, rng: SeededRng(31));
      state = state.copyWith(
        academyProgress: AcademyProgressService.unlockMvpCoreEntry(
          tree: tree,
          progress: state.academyProgress,
        ).progress,
      );

      for (final item in starterSetup.items) {
        for (var index = 0; index < item.quantity; index++) {
          final result = growshop.purchase(
            state: state,
            productId: item.productId,
            occurredAtUtc: now,
          );
          expect(result.succeeded, isTrue, reason: item.productId);
          state = result.state;
        }
      }
      expect(state.wallet.coins, 183);

      final firstSeed = seedshop.purchase(
        state: state,
        productId: 'seed_t1_01',
        occurredAtUtc: now.add(const Duration(seconds: 1)),
      );
      expect(firstSeed.succeeded, isTrue);
      expect(firstSeed.state.wallet.coins, 167);
      expect(
        parseInventory(firstSeed.state.inventory)
            .singleWhere((entry) => entry.itemId == 'seed_t1_01')
            .remainingUnits,
        3,
      );
    },
  );

  test(
    'Growshop enforces D-061/D-063/D-066, multi-slot bundles and 3 pots',
    () {
      final now = DateTime.utc(2026, 12, 16, 10);
      var state = GameState.initial(nowUtc: now, rng: SeededRng(5));

      // Locked before unit completion.
      expect(
        growshop.canBuy('tent_t1_01', state),
        GrowshopFailure.unlockRequired,
      );
      expect(
        growshop.canBuy('unknown_item', state),
        GrowshopFailure.unknownProduct,
      );
      // Non-MVP item rejected.
      expect(
        growshop.canBuy('sec_t1_out_01', state),
        GrowshopFailure.notActiveInMvp,
      );

      // Unlock MVP core Tier-1 entry.
      state = state.copyWith(
        academyProgress: AcademyProgressService.unlockMvpCoreEntry(
          tree: tree,
          progress: state.academyProgress,
        ).progress,
      );

      // Buy every item in the 317-coin starter setup; 183 coins remain.
      for (final item in starterSetup.items) {
        final res = growshop.purchase(
          state: state,
          productId: item.productId,
          occurredAtUtc: now,
        );
        expect(res.succeeded, isTrue, reason: item.productId);
        state = res.state;
      }
      expect(state.wallet.coins, 500 - 317);

      // Equip tent, LED, multi-slot ventilation bundle, timer, and 3 pots.
      for (final id in const [
        'tent_t1_01',
        'led_t1_01',
        'vent_t1_01',
        'led_acc_t1_01',
      ]) {
        final res = growshop.equipItem(state: state, productId: id);
        expect(res.succeeded, isTrue, reason: id);
        state = res.state;
      }
      expect(state.room.tent, 'tent_t1_01');
      expect(state.room.equipment.items['lamp']?.type, 'led_lamp');
      expect(state.room.equipment.items['exhaust']?.type, 'exhaust_fan');
      expect(
        state.room.equipment.items['carbon_filter']?.type,
        'carbon_filter',
      );
      expect(
        state.room.equipment.items['circulation']?.type,
        'circulation_fan',
      );
      expect(state.room.equipment.items['timer']?.type, 'timer');

      // Hybrid soil_t1_01 equips up to 3 pots; 4th is rejected cleanly.
      for (var i = 0; i < 3; i++) {
        final res = growshop.equipItem(state: state, productId: 'soil_t1_01');
        expect(res.succeeded, isTrue);
        state = res.state;
      }
      expect(
        growshop.equipItem(state: state, productId: 'soil_t1_01').failure,
        GrowshopFailure.slotLimitReached,
      );

      // Pure consumable cannot be equipped.
      expect(
        growshop.equipItem(state: state, productId: 'nut_t1_01').failure,
        GrowshopFailure.notEquipable,
      );
      // Unowned equipable item rejected.
      expect(
        growshop.equipItem(state: state, productId: 'tent_t1_02').failure,
        GrowshopFailure.notOwned,
      );

      // Equipment product IDs survive the canonical save/load round trip.
      final restored = GameState.fromJson(state.toJson());
      expect(restored.room.tent, 'tent_t1_01');
      expect(
        restored.room.equipment.items['lamp']?.attributes['sourceProductId'],
        'led_t1_01',
      );
      expect(
        restored.room.equipment.items['exhaust']?.attributes['sourceProductId'],
        'vent_t1_01',
      );

      // B1 Fix: Fan control works directly with AcademySkillTree unlocks!
      final ctx = ActionContext(realNowUtc: now, utcOffset: Duration.zero);
      final fanRes = PlayerActions.setFan(
        state: state,
        context: ctx,
        actionId: 'fan-1',
        equipmentId: 'exhaust',
        speed: 0.75,
      );
      expect(fanRes.status, ActionStatus.success);
    },
  );

  test('unequips installed products and preserves remaining equipment on save/load', () async {
    final now = DateTime.utc(2026, 12, 16, 10);
    var state = GameState.initial(nowUtc: now, rng: SeededRng(51));
    state = state.copyWith(
      academyProgress: AcademyProgressService.unlockMvpCoreEntry(
        tree: tree,
        progress: state.academyProgress,
      ).progress,
    );
    for (final id in const ['tent_t1_01', 'led_t1_01', 'vent_t1_01']) {
      state = growshop
          .purchase(state: state, productId: id, occurredAtUtc: now)
          .state;
      final equipped = growshop.equipItem(state: state, productId: id);
      expect(equipped.succeeded, isTrue, reason: id);
      state = equipped.state;
    }

    final removed = growshop.unequipItem(state: state, productId: 'vent_t1_01');
    expect(removed.succeeded, isTrue);
    expect(removed.state.room.equipment.items.containsKey('exhaust'), isFalse);
    expect(
      removed.state.room.equipment.items.containsKey('carbon_filter'),
      isFalse,
    );
    expect(
      removed.state.room.equipment.items.containsKey('circulation'),
      isFalse,
    );
    expect(removed.state.room.equipment.items.containsKey('lamp'), isTrue);
    expect(removed.state.room.tent, 'tent_t1_01');

    final directory = await Directory.systemTemp.createTemp(
      'growcrafter-equipment-save-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final repository = SaveRepository(directory: directory);
    await repository.save(removed.state);
    final loaded = await repository.load();

    expect(loaded, isNotNull);
    final restored = loaded!;
    expect(restored.room.equipment.items.containsKey('exhaust'), isFalse);
    expect(restored.room.equipment.items.containsKey('lamp'), isTrue);
    expect(restored.room.tent, 'tent_t1_01');
    expect(
      growshop.unequipItem(state: restored, productId: 'vent_t1_01').failure,
      GrowshopFailure.notInstalled,
    );
  });

  test('removing a replaced product cannot remove the newer slot owner', () {
    final now = DateTime.utc(2026, 12, 16, 10);
    var state = GameState.initial(nowUtc: now, rng: SeededRng(54));
    state = state.copyWith(
      academyProgress: AcademyProgressService.unlockMvpCoreEntry(
        tree: tree,
        progress: state.academyProgress,
      ).progress,
    );

    for (final id in const ['led_t1_01', 'led_t1_02']) {
      final purchased = growshop.purchase(
        state: state,
        productId: id,
        occurredAtUtc: now,
      );
      expect(purchased.succeeded, isTrue, reason: id);
      state = purchased.state;
    }

    final firstInstall = growshop.equipItem(
      state: state,
      productId: 'led_t1_01',
    );
    expect(firstInstall.succeeded, isTrue);
    final replacement = growshop.equipItem(
      state: firstInstall.state,
      productId: 'led_t1_02',
    );
    expect(replacement.succeeded, isTrue);
    expect(
      replacement
          .state
          .room
          .equipment
          .items['lamp']
          ?.attributes['sourceProductId'],
      'led_t1_02',
    );

    final staleRemoval = growshop.unequipItem(
      state: replacement.state,
      productId: 'led_t1_01',
    );
    expect(staleRemoval.succeeded, isFalse);
    expect(staleRemoval.failure, GrowshopFailure.notInstalled);
    expect(
      staleRemoval
          .state
          .room
          .equipment
          .items['lamp']
          ?.attributes['sourceProductId'],
      'led_t1_02',
    );

    final currentRemoval = growshop.unequipItem(
      state: replacement.state,
      productId: 'led_t1_02',
    );
    expect(currentRemoval.succeeded, isTrue);
    expect(
      currentRemoval.state.room.equipment.items.containsKey('lamp'),
      isFalse,
    );
  });

  test(
    'removing a pot bundle clears its placements but retains purchased stock',
    () {
      final now = DateTime.utc(2026, 12, 16, 10);
      var state = GameState.initial(nowUtc: now, rng: SeededRng(52));
      state = state.copyWith(
        academyProgress: AcademyProgressService.unlockMvpCoreEntry(
          tree: tree,
          progress: state.academyProgress,
        ).progress,
      );

      for (final id in const ['tent_t1_01', 'led_t1_01']) {
        state = growshop
            .purchase(state: state, productId: id, occurredAtUtc: now)
            .state;
        state = growshop.equipItem(state: state, productId: id).state;
      }
      for (var i = 0; i < 3; i++) {
        state = growshop
            .purchase(state: state, productId: 'soil_t1_01', occurredAtUtc: now)
            .state;
        final equipped = growshop.equipItem(
          state: state,
          productId: 'soil_t1_01',
        );
        expect(equipped.succeeded, isTrue);
        state = equipped.state;
      }

      expect(
        state.room.equipment.items.keys.where((key) => key.startsWith('pot_')),
        hasLength(3),
      );
      final removed = growshop.unequipItem(
        state: state,
        productId: 'soil_t1_01',
      );
      expect(removed.succeeded, isTrue);
      expect(
        removed.state.room.equipment.items.keys.where(
          (key) => key.startsWith('pot_'),
        ),
        isEmpty,
      );
      expect(removed.state.room.equipment.items.containsKey('lamp'), isTrue);
      expect(removed.state.room.tent, 'tent_t1_01');

      final stock = parseInventory(removed.state.inventory)
          .singleWhere((entry) => entry.itemId == 'soil_t1_01');
      expect(stock.quantity, 3);
      expect(stock.remainingUnits, 120);
      expect(
        growshop
            .unequipItem(state: removed.state, productId: 'soil_t1_01')
            .failure,
        GrowshopFailure.notInstalled,
      );
    },
  );

  test(
    'pot placement uses the first free slot instead of overwriting a gap',
    () {
      final now = DateTime.utc(2026, 12, 16, 10);
      final state = GameState.initial(nowUtc: now, rng: SeededRng(53)).copyWith(
        inventory: [InventoryEntry(itemId: 'soil_t1_01', quantity: 1).toJson()],
        room: GameState.initial(nowUtc: now, rng: SeededRng(53)).room.copyWith(
          equipment: EquipmentSetup(
            items: {
              'pot_1': EquipmentItemState(
                id: 'pot_1',
                type: 'fabric_pot',
                tier: 'tier_1',
                attributes: {'sourceProductId': 'soil_t1_01'},
              ),
              'pot_3': EquipmentItemState(
                id: 'pot_3',
                type: 'fabric_pot',
                tier: 'tier_1',
                attributes: {'sourceProductId': 'soil_t1_01'},
              ),
            },
          ),
        ),
      );

      final result = growshop.equipItem(state: state, productId: 'soil_t1_01');

      expect(result.succeeded, isTrue);
      expect(
        result.state.room.equipment.items.keys,
        containsAll(['pot_1', 'pot_2', 'pot_3']),
      );
      expect(result.state.room.equipment.items['pot_3']?.id, 'pot_3');
      expect(
        result
            .state
            .room
            .equipment
            .items['pot_3']
            ?.attributes['sourceProductId'],
        'soil_t1_01',
      );
      expect(result.state.room.equipment.items, hasLength(3));
    },
  );

  test('Seedshop enforces D-065 clone lock, seed packs and single-seed plant', () {
    final now = DateTime.utc(2026, 12, 16, 10);
    var state = GameState.initial(nowUtc: now, rng: SeededRng(9)).copyWith(
      academyProgress: AcademyProgressService.unlockMvpCoreEntry(
        tree: tree,
        progress: AcademyProgressState.empty,
      ).progress,
    );

    // Every single clone in seedshop_catalog.json is strictly blocked (D-065).
    final clones = seedCatalog.products.where((p) => p.unitType == 'clone');
    expect(clones, hasLength(15));
    for (final clone in clones) {
      final res = seedshop.purchase(
        state: state,
        productId: clone.id,
        occurredAtUtc: now,
      );
      expect(res.succeeded, isFalse);
      expect(res.failure, SeedshopFailure.cloneDisabledForMvp);
      expect(res.state, same(state));
      expect(
        () => strainMapping.entryForProduct(clone.id)!.toStrainDef(),
        throwsStateError,
      );
    }

    // Unknown product, locked product and insufficient coins are rejected.
    expect(
      seedshop.canBuy('unknown_seed', state),
      SeedshopFailure.unknownProduct,
    );
    expect(
      seedshop.canBuy(
        'seed_t1_01',
        GameState.initial(nowUtc: now, rng: SeededRng(1)),
      ),
      SeedshopFailure.unlockRequired,
    );
    expect(
      seedshop.canBuy('seed_t1_01', state.copyWith(wallet: Wallet(coins: 0))),
      SeedshopFailure.insufficientCoins,
    );

    // Regular seed rejected in MVP.
    expect(
      seedshop.canBuy('seed_t1_03', state),
      SeedshopFailure.notPlayableInMvp,
    );

    // Buy two 3-seed packs -> quantity=2, remainingUnits=6, then plant 1 -> 5 left!
    final buyPack = seedshop.purchase(
      state: state,
      productId: 'seed_t1_01',
      occurredAtUtc: now,
    );
    expect(buyPack.succeeded, isTrue);
    final buySecondPack = seedshop.purchase(
      state: buyPack.state,
      productId: 'seed_t1_01',
      occurredAtUtc: now.add(const Duration(seconds: 1)),
    );
    expect(buySecondPack.succeeded, isTrue);
    state = buySecondPack.state;
    final packEntry = parseInventory(state.inventory).single;
    expect(packEntry.quantity, 2);
    expect(packEntry.remainingUnits, 6);

    final shopTime = now.add(const Duration(seconds: 2));
    for (final id in const ['tent_t1_01', 'soil_t1_01']) {
      state = growshop
          .purchase(state: state, productId: id, occurredAtUtc: shopTime)
          .state;
      state = growshop.equipItem(state: state, productId: id).state;
    }

    final strain = strainMapping.entryForProduct('seed_t1_01')!.toStrainDef();
    final plantRes = PlayerActions.plantSeed(
      state: state,
      context: ActionContext(realNowUtc: now, utcOffset: Duration.zero),
      actionId: 'plant-1',
      slot: 0,
      seedId: 'seed_t1_01',
      strain: strain,
      potSizeLiters: 11,
      substrate: SubstrateType.preFertilized,
    );
    expect(plantRes.status, ActionStatus.success);
    expect(plantRes.state.plants, hasLength(1));
    final remainingPack = parseInventory(plantRes.state.inventory)
        .firstWhere((e) => e.itemId == 'seed_t1_01');
    expect(remainingPack.remainingUnits, 5);
  });

  test(
    'equipment mappings expose product-art slots without inventing assets',
    () {
      final lamp = equipMapping.entryFor('led_t1_01')!;
      expect(lamp.useCase, 'lighting');
      expect(
        lamp.visualizationStatus,
        EquipmentVisualizationStatus.assetPending,
      );
      expect(lamp.runtimeAssetId, isNull);
      expect(lamp.hasRuntimeAsset, isFalse);

      final consumable = equipMapping.entryFor('nut_t1_01')!;
      expect(consumable.useCase, 'consumable_supply');
      expect(consumable.useCase, 'consumable_supply');
      expect(
        consumable.visualizationStatus,
        EquipmentVisualizationStatus.inventoryOnly,
      );
      expect(consumable.isEquipable, isFalse);
    },
  );

  test('equipment artwork mappings validate exact approved manifest IDs', () {
    final manifest = _readJson('game_assets/runtime/manifest.json');
    final rawAssets = manifest['assets']! as List<Object?>;
    final approvedAssetIds = rawAssets
        .where(
          (asset) => (asset! as Map<String, Object?>)['status'] == 'approved',
        )
        .map((asset) => (asset! as Map<String, Object?>)['id']! as String)
        .toSet();

    expect(equipMapping.validateRuntimeAssets(approvedAssetIds), isEmpty);

    final malformed = jsonDecode(
      jsonEncode(
        _readJson('game_assets/runtime/data/growshop_equipment_mapping.json'),
      ),
    ) as Map<String, Object?>;
    final entries = malformed['entries']! as List<Object?>;
    final first = Map<String, Object?>.from(entries.first! as Map);
    first['runtime_asset_id'] = 'not-an-approved-runtime-asset';
    first['visualization_status'] = 'asset_ready';
    entries[0] = first;
    final invalidMapping = GrowshopEquipmentMapping.fromJson(malformed);

    expect(
      invalidMapping.validateRuntimeAssets(approvedAssetIds),
      contains(contains('references unknown runtime asset:')),
    );
  });

  test('installed products resolve only through declared equipment slots', () {
    final resolved = equipMapping.resolveInstalledProducts(const {
      'tent': 'tent_t1_01',
      'lamp': 'led_t1_01',
      'exhaust': 'vent_t1_01',
      'pot_1': 'soil_t1_01',
      'timer': 'led_t1_01',
      'utility': 'unknown_product',
    });

    expect(resolved.keys, containsAll(['tent', 'lamp', 'exhaust', 'pot_1']));
    expect(resolved['tent']?.productId, 'tent_t1_01');
    expect(
      resolved['lamp']?.visualizationStatus,
      EquipmentVisualizationStatus.assetPending,
    );
    expect(resolved['exhaust']?.productId, 'vent_t1_01');
    expect(resolved['pot_1']?.productId, 'soil_t1_01');
    expect(resolved.containsKey('timer'), isFalse);
    expect(resolved.containsKey('utility'), isFalse);
  });

  test('asset-ready equipment cannot omit its runtime asset ID', () {
    final malformed = jsonDecode(
      jsonEncode(
        _readJson('game_assets/runtime/data/growshop_equipment_mapping.json'),
      ),
    ) as Map<String, Object?>;
    final entries = malformed['entries']! as List<Object?>;
    final first = Map<String, Object?>.from(entries.first! as Map);
    first['visualization_status'] = 'asset_ready';
    first['runtime_asset_id'] = null;
    entries[0] = first;
    final invalidMapping = GrowshopEquipmentMapping.fromJson(malformed);

    expect(
      invalidMapping.validateRuntimeAssets(const <String>[]),
      contains(contains('asset_ready without runtime_asset_id')),
    );
  });

  test('non-MVP inventory items cannot be equipped from legacy saves', () {
    final now = DateTime.utc(2026, 12, 16, 10);
    final state = GameState.initial(nowUtc: now, rng: SeededRng(7)).copyWith(
      inventory: [
        InventoryEntry(itemId: 'sec_t1_out_01', quantity: 1).toJson(),
      ],
    );
    final result = growshop.equipItem(state: state, productId: 'sec_t1_out_01');
    expect(result.succeeded, isFalse);
    expect(result.failure, GrowshopFailure.notActiveInMvp);
    expect(result.state, same(state));
  });

  test('mapping parsers reject malformed versions and invalid entries', () {
    expect(
      () => GrowshopEquipmentMapping.fromJson({'schema_version': '2.0.0'}),
      throwsFormatException,
    );
    expect(
      () => StarterSetupConfig.fromJson({'schema_version': '2.0.0'}),
      throwsFormatException,
    );
    expect(
      () => SeedshopStrainMapping.fromJson({'schema_version': '2.0.0'}),
      throwsFormatException,
    );
    expect(
      () => EquipmentMappingEntry.fromJson({
        'product_id': 'x',
        'placement_kind': 'bad',
        'equipment_slots': <Object?>[],
        'max_installed': 1,
        'consumable_unit_type': 'none',
        'consumable_units_per_pack': 0,
        'mvp_active': true,
        'notes': '',
      }),
      throwsFormatException,
    );
  });
}
