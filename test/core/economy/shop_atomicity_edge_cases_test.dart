import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/growshop_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_service.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

Map<String, Object?> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  late AcademySkillTree skillTree;
  late GrowshopService growshop;
  late SeedshopService seedshop;

  const now = DateTime.utc(2027, 1, 2, 12);

  setUpAll(() {
    skillTree = AcademySkillTree.fromJson(
      _readJson('game_assets/runtime/data/skill_tree.json'),
    );
    final growCatalog = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/growshop_catalog.json'),
    );
    final seedCatalog = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/seedshop_catalog.json'),
    );
    final equipmentMapping = GrowshopEquipmentMapping.fromJson(
      _readJson('game_assets/runtime/data/growshop_equipment_mapping.json'),
    );
    final strainMapping = SeedshopStrainMapping.fromJson(
      _readJson('game_assets/runtime/data/seedshop_strain_mapping.json'),
    );
    growshop = GrowshopService(
      catalog: growCatalog,
      mapping: equipmentMapping,
    );
    seedshop = SeedshopService(
      catalog: seedCatalog,
      mapping: strainMapping,
    );
  });

  GameState newState() => GameState.initial(
    nowUtc: now,
    rng: SeededRng(18018),
  );

  GameState unlockMvpCoreEntry(GameState state) => state.copyWith(
    academyProgress: AcademyProgressService.unlockMvpCoreEntry(
      tree: skillTree,
      progress: state.academyProgress,
    ).progress,
  );

  void expectUnchanged(GameState result, GameState original) {
    expect(identical(result, original), isTrue);
    expect(result.toJson(), original.toJson());
  }

  group('GrowshopService atomicity', () {
    test('a locked product does not debit coins or change inventory', () {
      final state = newState();

      final result = growshop.purchase(
        state: state,
        productId: 'tent_t1_01',
        occurredAtUtc: now,
      );

      expect(result.succeeded, isFalse);
      expect(result.failure, GrowshopFailure.unlockRequired);
      expectUnchanged(result.state, state);
    });

    test('insufficient coins do not partially apply a purchase', () {
      final unlocked = unlockMvpCoreEntry(newState());
      final state = unlocked.copyWith(
        wallet: unlocked.wallet.copyWith(coins: 0),
      );

      final result = growshop.purchase(
        state: state,
        productId: 'tent_t1_01',
        occurredAtUtc: now,
      );

      expect(result.succeeded, isFalse);
      expect(result.failure, GrowshopFailure.insufficientCoins);
      expectUnchanged(result.state, state);
    });

    test('a full three-pot setup rejects another pot without mutation', () {
      final base = newState();
      final state = base.copyWith(
        inventory: [
          InventoryEntry(itemId: 'soil_t1_01', quantity: 1).toJson(),
        ],
        room: base.room.copyWith(
          equipment: EquipmentSetup(
            items: {
              for (var index = 1; index <= 3; index++)
                'pot_$index': EquipmentItemState(
                  id: 'pot_$index',
                  type: 'fabric_pot',
                  tier: 'tier_1',
                  attributes: {'sourceProductId': 'soil_t1_01'},
                ),
            },
          ),
        ),
      );

      final result = growshop.equipItem(
        state: state,
        productId: 'soil_t1_01',
      );

      expect(result.succeeded, isFalse);
      expect(result.failure, GrowshopFailure.slotLimitReached);
      expectUnchanged(result.state, state);
    });
  });

  group('SeedshopService atomicity', () {
    test('insufficient coins do not partially add a seed pack', () {
      final unlocked = unlockMvpCoreEntry(newState());
      final state = unlocked.copyWith(
        wallet: unlocked.wallet.copyWith(coins: 0),
      );

      final result = seedshop.purchase(
        state: state,
        productId: 'seed_t1_01',
        occurredAtUtc: now,
      );

      expect(result.succeeded, isFalse);
      expect(result.failure, SeedshopFailure.insufficientCoins);
      expectUnchanged(result.state, state);
    });
  });
}
