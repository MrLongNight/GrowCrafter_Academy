import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Rejection reasons for Growshop purchase and placement operations.
enum GrowshopFailure {
  /// Product does not exist in `growshop_catalog.json`.
  unknownProduct,

  /// Product is not active in MVP v1.0 (`mvp_active: false`).
  notActiveInMvp,

  /// None of `unlock_any_of` has been completed yet (`D-061`).
  unlockRequired,

  /// Wallet does not hold enough coins (`price_coins`, `D-063`).
  insufficientCoins,

  /// Product is not currently owned in the player's inventory.
  notOwned,

  /// Product is not explicitly mapped as equipable (`D-066`).
  notEquipable,

  /// Maximum installed limit (for example 3 pots) is already reached.
  slotLimitReached,

  /// Product is not currently installed in the room.
  notInstalled,
}

/// Immutable result of a Growshop eligibility check or transaction.
final class GrowshopResult {
  /// Creates a Growshop result.
  const GrowshopResult({
    required this.state,
    required this.succeeded,
    this.failure,
  });

  /// Resulting game state (unchanged on failure).
  final GameState state;

  /// Whether the check or operation succeeded.
  final bool succeeded;

  /// Typed failure reason when [succeeded] is false.
  final GrowshopFailure? failure;
}

/// Runtime Growshop (`S01_growshop`) backed by `growshop_catalog.json` and
/// `growshop_equipment_mapping.json` (`D-061`, `D-063`, `D-066`).
final class GrowshopService {
  /// Creates a Growshop service for [catalog] and [mapping].
  const GrowshopService({required this.catalog, required this.mapping});

  /// Loaded Growshop product catalogue.
  final ProductCatalog catalog;

  /// Explicit placement and consumption mapping.
  final GrowshopEquipmentMapping mapping;

  /// Products marked `mvp_active: true` in source order.
  List<ProductCatalogProduct> get mvpProducts =>
      List<ProductCatalogProduct>.unmodifiable(
        catalog.products.where(
          (product) => mapping.entryFor(product.id)?.mvpActive ?? false,
        ),
      );

  /// Evaluates whether [productId] may be purchased in [state] without mutating.
  GrowshopFailure? canBuy(String productId, GameState state) {
    final product = catalog.productById(productId);
    final mapEntry = mapping.entryFor(productId);
    if (product == null || mapEntry == null) {
      return GrowshopFailure.unknownProduct;
    }
    if (!mapEntry.mvpActive) {
      return GrowshopFailure.notActiveInMvp;
    }
    if (!AcademyProgressService.isProductUnlocked(
      product,
      state.academyProgress,
    )) {
      return GrowshopFailure.unlockRequired;
    }
    if (state.wallet.coins < product.priceCoins) {
      return GrowshopFailure.insufficientCoins;
    }
    return null;
  }

  /// Atomically debits `price_coins` (`D-063`) and adds [productId] to inventory.
  GrowshopResult purchase({
    required GameState state,
    required String productId,
    required DateTime occurredAtUtc,
  }) {
    final error = canBuy(productId, state);
    if (error != null) {
      return GrowshopResult(state: state, succeeded: false, failure: error);
    }
    final product = catalog.productById(productId)!;
    final mapEntry = mapping.entryFor(productId)!;
    final debit = state.wallet.debit(
      amount: product.priceCoins,
      reason: SpendReason.shopPurchase,
      atUtc: occurredAtUtc,
    );
    if (debit is! WalletTransactionApplied) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.insufficientCoins,
      );
    }
    final inventory = parseInventory(state.inventory);
    final updated = <InventoryEntry>[];
    var found = false;
    final unitsPerPack = mapEntry.consumableUnitsPerPack > 0
        ? mapEntry.consumableUnitsPerPack
        : null;
    for (final entry in inventory) {
      if (entry.itemId == product.id) {
        found = true;
        updated.add(
          InventoryEntry(
            itemId: entry.itemId,
            quantity: entry.quantity + 1,
            remainingUnits: unitsPerPack == null
                ? entry.remainingUnits
                : (entry.remainingUnits ?? 0) + unitsPerPack,
          ),
        );
      } else {
        updated.add(entry);
      }
    }
    if (!found) {
      updated.add(
        InventoryEntry(
          itemId: product.id,
          quantity: 1,
          remainingUnits: unitsPerPack,
        ),
      );
    }
    return GrowshopResult(
      state: state.copyWith(
        wallet: debit.wallet,
        inventory: updated.map((e) => e.toJson()).toList(),
      ),
      succeeded: true,
    );
  }

  /// Installs an owned [productId] strictly via [mapping] (`D-066`).
  ///
  /// Handles single-slot equipment, multi-slot bundles (such as `vent_t1_01`),
  /// and hybrid pot+soil bundles (such as `soil_t1_01`, up to 3 pots).
  GrowshopResult equipItem({
    required GameState state,
    required String productId,
  }) {
    final product = catalog.productById(productId);
    final mapEntry = mapping.entryFor(productId);
    if (product == null || mapEntry == null) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.unknownProduct,
      );
    }
    if (!mapEntry.mvpActive) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.notActiveInMvp,
      );
    }
    if (!mapEntry.isEquipable) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.notEquipable,
      );
    }
    final inventory = parseInventory(state.inventory);
    final owned = inventory.where((e) => e.itemId == productId).firstOrNull;
    if (owned == null || owned.quantity < 1) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.notOwned,
      );
    }

    final items = Map<String, EquipmentItemState>.from(
      state.room.equipment.items,
    );
    var tent = state.room.tent;
    final tierLabel = 'tier_${product.tier}';
    final stats = _numericAttributes(product.simStats);

    for (final slot in mapEntry.equipmentSlots) {
      if (slot == 'utility') continue;
      if (slot == 'pot') {
        final existingPots = items.values
            .where((item) => item.type == 'fabric_pot' || item.type == 'pot')
            .length;
        if (existingPots >= mapEntry.maxInstalled) {
          return GrowshopResult(
            state: state,
            succeeded: false,
            failure: GrowshopFailure.slotLimitReached,
          );
        }
        var potIndex = 1;
        while (items.containsKey('pot_$potIndex')) {
          potIndex++;
        }
        final potKey = 'pot_$potIndex';
        items[potKey] = EquipmentItemState(
          id: potKey,
          type: 'fabric_pot',
          tier: tierLabel,
          attributes: {'sourceProductId': product.id, ...stats},
        );
        continue;
      }
      if (slot == 'tent') {
        tent = product.id;
      }
      final canonicalType = _canonicalSimulationType(slot, product.id);
      items[slot] = EquipmentItemState(
        id: slot,
        type: canonicalType,
        tier: tierLabel,
        attributes: {'sourceProductId': product.id, ...stats},
      );
    }

    return GrowshopResult(
      state: state.copyWith(
        room: state.room.copyWith(
          tent: tent,
          equipment: EquipmentSetup(items: items),
        ),
      ),
      succeeded: true,
    );
  }

  /// Removes all room placements belonging to [productId].
  ///
  /// The purchased inventory entry is retained. Multi-slot bundles are removed
  /// atomically, and repeated pot placements from the same product are all
  /// removed together so the inventory action has one unambiguous result.
  GrowshopResult unequipItem({
    required GameState state,
    required String productId,
  }) {
    final mapEntry = mapping.entryFor(productId);
    if (mapEntry == null) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.unknownProduct,
      );
    }
    if (!mapEntry.isEquipable) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.notEquipable,
      );
    }

    final items = Map<String, EquipmentItemState>.from(
      state.room.equipment.items,
    );
    var removed = false;
    var clearTent = false;
    for (final slot in mapEntry.equipmentSlots) {
      if (slot == 'utility') continue;
      if (slot == 'tent' && state.room.tent == productId) {
        clearTent = true;
        removed = true;
      }
      if (slot == 'pot') {
        final matchingKeys = items.entries
            .where(
              (entry) =>
                  entry.value.attributes['sourceProductId'] == productId,
            )
            .map((entry) => entry.key)
            .toList();
        for (final key in matchingKeys) {
          items.remove(key);
          removed = true;
        }
        continue;
      }
      final installed = items[slot];
      if (installed?.attributes['sourceProductId'] == productId) {
        items.remove(slot);
        removed = true;
      }
    }

    if (!removed) {
      return GrowshopResult(
        state: state,
        succeeded: false,
        failure: GrowshopFailure.notInstalled,
      );
    }
    return GrowshopResult(
      state: state.copyWith(
        room: state.room.copyWith(
          clearTent: clearTent,
          equipment: EquipmentSetup(items: items),
        ),
      ),
      succeeded: true,
    );
  }
}

String _canonicalSimulationType(String slot, String fallback) => switch (slot) {
  'tent' => 'grow_tent',
  'lamp' => 'led_lamp',
  'exhaust' => 'exhaust_fan',
  'carbon_filter' => 'carbon_filter',
  'circulation' => 'circulation_fan',
  'measurement' => 'thermo_hygrometer',
  'timer' => 'timer',
  'security' => 'tent_lock',
  'pot' => 'fabric_pot',
  _ => fallback,
};

Map<String, Object?> _numericAttributes(Map<String, Object?> raw) => {
  for (final entry in raw.entries)
    if (entry.value is num || entry.value is bool || entry.value is String)
      entry.key: entry.value,
};
