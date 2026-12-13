import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/shop_service.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Creates a test state with the supplied shop categories unlocked.
GameState withUnlockedCategories(GameState state, Set<String> categories) =>
    state.copyWith(
      unlocks: state.unlocks.copyWith(categories: categories.toList()),
    );

Future<ShopCatalog> loadCatalog() async => ShopCatalog.fromJson(
  jsonDecode(await File('assets/data/catalog.json').readAsString())
      as Map<String, Object?>,
);

void main() {
  late ShopCatalog catalog;
  final now = DateTime.utc(2026, 12, 13);
  setUpAll(() async => catalog = await loadCatalog());

  test(
    'purchase debits wallet and credits inventory as one immutable transition',
    () {
      final initial = GameState.initial(nowUtc: now, rng: SeededRng(1));
      final result = ShopService.purchase(
        itemId: 'grow_tent',
        catalog: catalog,
        state: withUnlockedCategories(initial, {'climate_tent'}),
        atUtc: now,
      );
      expect(result, isA<ShopPurchaseApplied>());
      final updated = (result as ShopPurchaseApplied).state;
      expect(updated.wallet.coins, 410);
      expect(updated.wallet.ledger.single.reason.name, 'shopPurchase');
      expect(updated.inventory, [
        {'itemId': 'grow_tent', 'quantity': 1},
      ]);
      expect(initial.wallet.coins, 500);
      expect(initial.inventory, isEmpty);
    },
  );

  test('merges repeat purchases and tracks measured consumable stock', () {
    var state = GameState.initial(nowUtc: now, rng: SeededRng(2));
    for (var i = 0; i < 2; i++) {
      state = (ShopService.purchase(
        itemId: 'substrate_mix',
        catalog: catalog,
        state: withUnlockedCategories(state, {'substrate_pots'}),
        atUtc: now.add(Duration(minutes: i)),
      ) as ShopPurchaseApplied).state;
    }
    expect(state.inventory.single, {
      'itemId': 'substrate_mix',
      'quantity': 2,
      'remainingUnits': 40.0,
    });
    final used = ShopService.consumeInventory(
      itemId: 'substrate_mix',
      amount: 4.5,
      state: state,
    ) as InventoryConsumptionApplied;
    expect(used.state.inventory.single, {
      'itemId': 'substrate_mix',
      'quantity': 2,
      'remainingUnits': 35.5,
    });
    expect(
      ShopService.consumeInventory(
        itemId: 'substrate_mix',
        amount: 36,
        state: used.state,
      ),
      isA<InventoryConsumptionRejected>(),
    );
  });

  test('locked and unaffordable purchases leave the state untouched', () {
    final initial = GameState.initial(nowUtc: now, rng: SeededRng(3));
    final locked = ShopService.purchase(
      itemId: 'amber_drift_seed_pack',
      catalog: catalog,
      state: initial,
      atUtc: now,
    ) as ShopPurchaseRejected;
    final poorState = initial.copyWith(
      wallet: initial.wallet.copyWith(coins: 20),
    );
    final poor = ShopService.purchase(
      itemId: 'grow_tent',
      catalog: catalog,
      state: withUnlockedCategories(poorState, {'climate_tent'}),
      atUtc: now,
    ) as ShopPurchaseRejected;
    expect(locked.reason, ShopPurchaseFailure.categoryLocked);
    expect(poor.reason, ShopPurchaseFailure.insufficientCoins);
    expect(initial.wallet.coins, 500);
    expect(initial.inventory, isEmpty);
  });

  test('installs owned tent and equipment and consumes the installed copy', () {
    var state = GameState.initial(nowUtc: now, rng: SeededRng(4));
    for (final id in ['grow_tent', 'led_lamp']) {
      final item = catalog.itemById(id)!;
      state = (ShopService.purchase(
        itemId: id,
        catalog: catalog,
        state: withUnlockedCategories(state, {item.categoryId}),
        atUtc: now,
      ) as ShopPurchaseApplied).state;
      state = (ShopService.equipItem(
        itemId: id,
        catalog: catalog,
        state: state,
      ) as ShopEquipApplied).state;
    }
    expect(state.room.tent, 'grow_tent');
    expect(state.room.plantSlots, 3);
    expect(state.room.equipment.items['led_lamp']?.type, 'led_lamp');
    expect(state.inventory, isEmpty);
    expect(
      ShopService.equipItem(
        itemId: 'grow_tent',
        catalog: catalog,
        state: state,
      ),
      isA<ShopEquipRejected>(),
    );
  });

  test('tracks multiple installed pots from one inventory stack', () {
    var state = GameState.initial(nowUtc: now, rng: SeededRng(9));
    for (var i = 0; i < 2; i++) {
      state = (ShopService.purchase(
        itemId: 'fabric_pot',
        catalog: catalog,
        state: withUnlockedCategories(state, {'substrate_pots'}),
        atUtc: now.add(Duration(minutes: i)),
      ) as ShopPurchaseApplied).state;
    }
    for (var i = 0; i < 2; i++) {
      state = (ShopService.equipItem(
        itemId: 'fabric_pot',
        catalog: catalog,
        state: state,
      ) as ShopEquipApplied).state;
    }
    expect(
      state.room.equipment.items['fabric_pot']?.attributes['quantity'],
      2,
    );
    expect(state.inventory, isEmpty);
  });

  test('compatibility mismatch warns without blocking installation', () {
    final source = catalog.toJson();
    final rawItems = source['items']! as List<Object?>;
    final items = rawItems.map((raw) {
      final item = Map<String, Object?>.from(raw! as Map);
      final specs = Map<String, Object?>.from(item['specs']! as Map);
      if (item['id'] == 'grow_tent') specs['maxLampWatts'] = 100;
      if (item['id'] == 'led_lamp') specs['wattage'] = 200;
      return {...item, 'specs': specs};
    }).toList();
    final custom = ShopCatalog.fromJson({...source, 'items': items});
    var state = GameState.initial(nowUtc: now, rng: SeededRng(5));
    final tent = custom.itemById('grow_tent')!;
    state = (ShopService.purchase(
      itemId: tent.id,
      catalog: custom,
      state: withUnlockedCategories(state, {tent.categoryId}),
      atUtc: now,
    ) as ShopPurchaseApplied).state;
    state = (ShopService.equipItem(
      itemId: tent.id,
      catalog: custom,
      state: state,
    ) as ShopEquipApplied).state;
    final lamp = custom.itemById('led_lamp')!;
    state = (ShopService.purchase(
      itemId: lamp.id,
      catalog: custom,
      state: withUnlockedCategories(state, {lamp.categoryId}),
      atUtc: now,
    ) as ShopPurchaseApplied).state;
    final installed = ShopService.equipItem(
      itemId: lamp.id,
      catalog: custom,
      state: state,
    ) as ShopEquipApplied;
    expect(
      installed.warnings,
      contains(ShopCompatibilityWarning.lampExceedsTentCapacity),
    );
    expect(
      installed.state.room.equipment.items.containsKey('led_lamp'),
      isTrue,
    );
  });

  test('consumes discrete packages only in whole units', () {
    final initial = GameState.initial(nowUtc: now, rng: SeededRng(6));
    final bought = ShopService.purchase(
      itemId: 'nutrient_set',
      catalog: catalog,
      state: withUnlockedCategories(initial, {'nutrients'}),
      atUtc: now,
    ) as ShopPurchaseApplied;
    expect(
      ShopService.consumeInventory(
        itemId: 'nutrient_set',
        amount: 0.5,
        state: bought.state,
      ),
      isA<InventoryConsumptionRejected>(),
    );
    final used = ShopService.consumeInventory(
      itemId: 'nutrient_set',
      amount: 1,
      state: bought.state,
    ) as InventoryConsumptionApplied;
    expect(used.state.inventory, isEmpty);
  });
}
