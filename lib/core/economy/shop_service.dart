import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Result of the non-mutating purchase availability check.
enum ShopAvailability {
  /// Item exists, is unlocked and is affordable.
  available,

  /// Item identifier is absent from the catalogue.
  unknownItem,

  /// The item's course category is locked.
  categoryLocked,

  /// Wallet balance is below the item's price.
  insufficientCoins,
}

/// Why a purchase was rejected.
enum ShopPurchaseFailure {
  /// Item identifier is absent from the catalogue.
  unknownItem,

  /// The item's course category is locked.
  categoryLocked,

  /// Wallet balance is below the item's price.
  insufficientCoins,
}

/// Base result of an atomic purchase.
sealed class ShopPurchaseResult {
  const ShopPurchaseResult();
}

/// Purchase completed with a new immutable game state.
final class ShopPurchaseApplied extends ShopPurchaseResult {
  const ShopPurchaseApplied({required this.state, required this.item});

  /// Updated state containing the wallet debit and inventory credit.
  final GameState state;

  /// Purchased catalogue item.
  final ShopItem item;
}

/// Purchase rejected without changing the state.
final class ShopPurchaseRejected extends ShopPurchaseResult {
  const ShopPurchaseRejected(this.reason);

  /// Reason the purchase was rejected.
  final ShopPurchaseFailure reason;
}

/// Equipment slots represented by the MVP room state.
enum EquipmentSlot {
  /// Grow tent.
  tent,

  /// Main LED lamp.
  lamp,

  /// Exhaust ventilation.
  exhaust,

  /// Carbon filter.
  carbonFilter,

  /// Air circulation fan.
  circulation,

  /// Temperature and humidity measurement.
  measurement,

  /// Lighting timer.
  timer,

  /// Tent security lock.
  security,

  /// Plant pot.
  pot,

  /// Reusable hand tool or post-harvest equipment.
  utility,
}

/// Non-blocking compatibility findings.
enum ShopCompatibilityWarning {
  /// Lamp power exceeds the tent's declared supported power.
  lampExceedsTentCapacity,

  /// Exhaust airflow exceeds the tent's declared supported airflow.
  exhaustExceedsTentCapacity,
}

/// Why equipment installation failed.
enum ShopEquipFailure {
  /// No uninstalled copy is present in inventory.
  notOwned,

  /// The item is already installed.
  alreadyEquipped,

  /// The catalogue item is a consumable, not installable equipment.
  notEquipment,

  /// Another item already occupies the unique slot.
  slotOccupied,
}

/// Base result of an equipment installation.
sealed class ShopEquipResult {
  const ShopEquipResult();
}

/// Equipment installed successfully.
final class ShopEquipApplied extends ShopEquipResult {
  ShopEquipApplied({
    required this.state,
    required this.item,
    List<ShopCompatibilityWarning> warnings = const [],
  }) : warnings = List.unmodifiable(warnings);

  /// Updated state with the item installed and inventory decremented.
  final GameState state;

  /// Installed catalogue item.
  final ShopItem item;

  /// Non-blocking compatibility findings.
  final List<ShopCompatibilityWarning> warnings;
}

/// Equipment installation rejected without mutating state.
final class ShopEquipRejected extends ShopEquipResult {
  const ShopEquipRejected(this.reason);

  /// Reason installation was rejected.
  final ShopEquipFailure reason;
}

/// Why inventory consumption failed.
enum InventoryConsumptionFailure {
  /// The item is not present in inventory.
  notOwned,

  /// The amount is not a positive supported quantity.
  invalidAmount,

  /// Inventory does not contain enough remaining material.
  insufficientQuantity,
}

/// Base result of consuming inventory.
sealed class InventoryConsumptionResult {
  const InventoryConsumptionResult();
}

/// Inventory consumption succeeded.
final class InventoryConsumptionApplied extends InventoryConsumptionResult {
  const InventoryConsumptionApplied(this.state);

  /// State with the consumed inventory amount removed.
  final GameState state;
}

/// Inventory consumption failed without changing state.
final class InventoryConsumptionRejected extends InventoryConsumptionResult {
  const InventoryConsumptionRejected(this.reason);

  /// Reason consumption was rejected.
  final InventoryConsumptionFailure reason;
}

/// Immutable transitions for shop purchases, inventory and room equipment.
abstract final class ShopService {
  /// Checks catalogue membership, course unlock and wallet affordability.
  static ShopAvailability canBuy({
    required String itemId,
    required ShopCatalog catalog,
    required CourseUnlockState unlockState,
    required Wallet wallet,
  }) {
    final item = catalog.itemById(itemId);
    if (item == null) return ShopAvailability.unknownItem;
    if (!unlockState.unlockedCategoryIds.contains(item.categoryId)) {
      return ShopAvailability.categoryLocked;
    }
    if (wallet.coins < item.basePrice) {
      return ShopAvailability.insufficientCoins;
    }
    return ShopAvailability.available;
  }

  /// Debits the wallet and credits one package to inventory atomically.
  static ShopPurchaseResult purchase({
    required String itemId,
    required ShopCatalog catalog,
    required GameState state,
    required DateTime atUtc,
  }) {
    final availability = canBuy(
      itemId: itemId,
      catalog: catalog,
      unlockState: CourseUnlockState(
        unlockedCategoryIds: state.unlocks.categories.toSet(),
      ),
      wallet: state.wallet,
    );
    final failure = switch (availability) {
      ShopAvailability.available => null,
      ShopAvailability.unknownItem => ShopPurchaseFailure.unknownItem,
      ShopAvailability.categoryLocked => ShopPurchaseFailure.categoryLocked,
      ShopAvailability.insufficientCoins =>
        ShopPurchaseFailure.insufficientCoins,
    };
    if (failure != null) return ShopPurchaseRejected(failure);

    final item = catalog.itemById(itemId)!;
    final debit = state.wallet.debit(
      amount: item.basePrice,
      reason: SpendReason.shopPurchase,
      atUtc: atUtc,
    );
    if (debit is! WalletTransactionApplied) {
      return const ShopPurchaseRejected(ShopPurchaseFailure.insufficientCoins);
    }

    final entries = parseInventory(state.inventory).toList();
    final index = entries.indexWhere((entry) => entry.itemId == itemId);
    final units = _initialUnits(item);
    if (index == -1) {
      entries.add(
        InventoryEntry(itemId: itemId, quantity: 1, remainingUnits: units),
      );
    } else {
      final current = entries[index];
      entries[index] = InventoryEntry(
        itemId: itemId,
        quantity: current.quantity + 1,
        remainingUnits: current.remainingUnits == null || units == null
            ? null
            : current.remainingUnits! + units,
      );
    }
    return ShopPurchaseApplied(
      state: state.copyWith(
        wallet: debit.wallet,
        inventory: entries.map((entry) => entry.toJson()).toList(),
      ),
      item: item,
    );
  }

  /// Installs owned equipment; oversized items produce a warning, not a block.
  static ShopEquipResult equipItem({
    required String itemId,
    required ShopCatalog catalog,
    required GameState state,
  }) {
    final item = catalog.itemById(itemId);
    if (item == null) {
      return const ShopEquipRejected(ShopEquipFailure.notOwned);
    }
    final slot = _slot(item.id);
    if (slot == null) {
      return const ShopEquipRejected(ShopEquipFailure.notEquipment);
    }
    final entries = parseInventory(state.inventory).toList();
    final index = entries.indexWhere(
      (entry) => entry.itemId == itemId && entry.quantity > 0,
    );
    if (index < 0) {
      final installed =
          state.room.tent == itemId ||
          state.room.equipment.items.containsKey(itemId);
      return ShopEquipRejected(
        installed
            ? ShopEquipFailure.alreadyEquipped
            : ShopEquipFailure.notOwned,
      );
    }
    if (slot == EquipmentSlot.tent && state.room.tent != null) {
      return const ShopEquipRejected(ShopEquipFailure.slotOccupied);
    }
    if (slot != EquipmentSlot.tent &&
        slot != EquipmentSlot.utility &&
        slot != EquipmentSlot.pot &&
        state.room.equipment.items.values.any(
          (entry) => _installedSlot(entry.id) == slot,
        )) {
      return const ShopEquipRejected(ShopEquipFailure.slotOccupied);
    }

    final owned = entries[index];
    if (owned.quantity == 1) {
      entries.removeAt(index);
    } else {
      entries[index] = InventoryEntry(
        itemId: itemId,
        quantity: owned.quantity - 1,
        remainingUnits: owned.remainingUnits,
      );
    }

    final existingEquipment = state.room.equipment.items[itemId];
    final equipmentAttributes = <String, Object?>{...item.specs};
    if (slot == EquipmentSlot.pot) {
      final installedCount = existingEquipment?.attributes['quantity'];
      equipmentAttributes['quantity'] = installedCount is int
          ? installedCount + 1
          : existingEquipment == null
          ? 1
          : 2;
    }

    final room = slot == EquipmentSlot.tent
        ? state.room.copyWith(
            tent: itemId,
            plantSlots: _plantSlots(item, state.room.plantSlots),
          )
        : state.room.copyWith(
            equipment: state.room.equipment.copyWith(
              items: {
                ...state.room.equipment.items,
                itemId: EquipmentItemState(
                  id: itemId,
                  type: item.id,
                  tier: item.specs['tier'] is String
                      ? item.specs['tier']! as String
                      : 'basic',
                  attributes: equipmentAttributes,
                ),
              },
            ),
          );
    return ShopEquipApplied(
      state: state.copyWith(
        room: room,
        inventory: entries.map((entry) => entry.toJson()).toList(),
      ),
      item: item,
      warnings: _warnings(item, slot, state, catalog),
    );
  }

  /// Consumes measured units or whole packages from a stack.
  static InventoryConsumptionResult consumeInventory({
    required String itemId,
    required double amount,
    required GameState state,
  }) {
    if (!amount.isFinite || amount <= 0) {
      return const InventoryConsumptionRejected(
        InventoryConsumptionFailure.invalidAmount,
      );
    }
    final entries = parseInventory(state.inventory).toList();
    final index = entries.indexWhere((entry) => entry.itemId == itemId);
    if (index < 0) {
      return const InventoryConsumptionRejected(
        InventoryConsumptionFailure.notOwned,
      );
    }
    final entry = entries[index];
    if (entry.remainingUnits != null) {
      if (amount > entry.remainingUnits!) {
        return const InventoryConsumptionRejected(
          InventoryConsumptionFailure.insufficientQuantity,
        );
      }
      final left = entry.remainingUnits! - amount;
      if (left <= 0.000001) {
        entries.removeAt(index);
      } else {
        entries[index] = InventoryEntry(
          itemId: itemId,
          quantity: entry.quantity,
          remainingUnits: left,
        );
      }
    } else {
      if (amount != amount.roundToDouble()) {
        return const InventoryConsumptionRejected(
          InventoryConsumptionFailure.invalidAmount,
        );
      }
      final count = amount.toInt();
      if (count > entry.quantity) {
        return const InventoryConsumptionRejected(
          InventoryConsumptionFailure.insufficientQuantity,
        );
      }
      if (count == entry.quantity) {
        entries.removeAt(index);
      } else {
        entries[index] = InventoryEntry(
          itemId: itemId,
          quantity: entry.quantity - count,
        );
      }
    }
    return InventoryConsumptionApplied(
      state.copyWith(
        inventory: entries.map((value) => value.toJson()).toList(),
      ),
    );
  }

  static double? _initialUnits(ShopItem item) {
    final volume = item.specs['volumeLiters'];
    final count = item.specs['packCount'];
    if (volume is num && volume > 0) return volume.toDouble();
    if (count is num && count > 0) return count.toDouble();
    return null;
  }

  static int _plantSlots(ShopItem item, int fallback) {
    final value = item.specs['plantSlots'];
    return value is int ? value.clamp(0, 3) : fallback;
  }

  static EquipmentSlot? _slot(String id) => switch (id) {
    'grow_tent' => EquipmentSlot.tent,
    'led_lamp' => EquipmentSlot.lamp,
    'exhaust_fan' => EquipmentSlot.exhaust,
    'carbon_filter' => EquipmentSlot.carbonFilter,
    'circulation_fan' => EquipmentSlot.circulation,
    'thermo_hygrometer' => EquipmentSlot.measurement,
    'timer' => EquipmentSlot.timer,
    'tent_lock' => EquipmentSlot.security,
    'fabric_pot' => EquipmentSlot.pot,
    'watering_can' ||
    'pruning_scissors' ||
    'drying_net' ||
    'storage_jars' ||
    'precision_scale' ||
    'lockable_box' => EquipmentSlot.utility,
    _ => null,
  };

  static EquipmentSlot? _installedSlot(String id) => _slot(id);

  static List<ShopCompatibilityWarning> _warnings(
    ShopItem item,
    EquipmentSlot slot,
    GameState state,
    ShopCatalog catalog,
  ) {
    final tentId = state.room.tent;
    if (tentId == null) return const [];
    final tent = catalog.itemById(tentId);
    if (tent == null) return const [];
    final warnings = <ShopCompatibilityWarning>[];
    if (slot == EquipmentSlot.lamp) {
      final power = item.specs['wattage'];
      final limit = tent.specs['maxLampWatts'];
      if (power is num && limit is num && power > limit) {
        warnings.add(ShopCompatibilityWarning.lampExceedsTentCapacity);
      }
    }
    if (slot == EquipmentSlot.exhaust) {
      final airflow = item.specs['airflowM3h'];
      final limit = tent.specs['maxAirflowM3h'];
      if (airflow is num && limit is num && airflow > limit) {
        warnings.add(ShopCompatibilityWarning.exhaustExceedsTentCapacity);
      }
    }
    return List.unmodifiable(warnings);
  }
}
