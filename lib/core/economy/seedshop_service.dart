import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Rejection reasons for Seedshop (`S02_seedshop`) operations.
enum SeedshopFailure {
  /// Product does not exist in `seedshop_catalog.json`.
  unknownProduct,

  /// Offer is a clone, strictly disabled until F1 + Legal Review (`D-065`).
  cloneDisabledForMvp,

  /// Seed type (for example regular seeds) is not playable in MVP v1.0.
  notPlayableInMvp,

  /// None of `unlock_any_of` has been completed yet (`D-061`).
  unlockRequired,

  /// Wallet does not hold enough coins (`price_coins`, `D-063`).
  insufficientCoins,
}

/// Immutable result of a Seedshop purchase attempt.
final class SeedshopResult {
  /// Creates a Seedshop result.
  const SeedshopResult({
    required this.state,
    required this.succeeded,
    this.failure,
  });

  /// Resulting game state (unchanged on failure).
  final GameState state;

  /// Whether the operation succeeded.
  final bool succeeded;

  /// Typed failure reason when [succeeded] is false.
  final SeedshopFailure? failure;
}

/// Runtime Seedshop (`S02_seedshop`) backed by `seedshop_catalog.json` and
/// `seedshop_strain_mapping.json` (`D-061`, `D-063`, `D-065`).
final class SeedshopService {
  /// Creates a Seedshop service for [catalog] and [mapping].
  const SeedshopService({required this.catalog, required this.mapping});

  /// Loaded Seedshop product catalogue.
  final ProductCatalog catalog;

  /// Seedshop-to-simulation genetics mapping.
  final SeedshopStrainMapping mapping;

  /// Evaluates whether [productId] may be purchased in [state] without mutating.
  SeedshopFailure? canBuy(String productId, GameState state) {
    final product = catalog.productById(productId);
    final strainEntry = mapping.entryForProduct(productId);
    if (product == null || strainEntry == null) {
      return SeedshopFailure.unknownProduct;
    }
    if (product.unitType == 'clone' || strainEntry.isClone) {
      return SeedshopFailure.cloneDisabledForMvp;
    }
    if (!strainEntry.mvpPlayable) {
      return SeedshopFailure.notPlayableInMvp;
    }
    if (!AcademyProgressService.isProductUnlocked(
      product,
      state.academyProgress,
    )) {
      return SeedshopFailure.unlockRequired;
    }
    if (state.wallet.coins < product.priceCoins) {
      return SeedshopFailure.insufficientCoins;
    }
    return null;
  }

  /// Purchases one seed pack, adding `pack_size` individual seeds to inventory.
  ///
  /// Clones are strictly blocked (`D-065`) and never mutate inventory or plants.
  SeedshopResult purchase({
    required GameState state,
    required String productId,
    required DateTime occurredAtUtc,
  }) {
    final error = canBuy(productId, state);
    if (error != null) {
      return SeedshopResult(state: state, succeeded: false, failure: error);
    }
    final product = catalog.productById(productId)!;
    final debit = state.wallet.debit(
      amount: product.priceCoins,
      reason: SpendReason.shopPurchase,
      atUtc: occurredAtUtc,
    );
    if (debit is! WalletTransactionApplied) {
      return SeedshopResult(
        state: state,
        succeeded: false,
        failure: SeedshopFailure.insufficientCoins,
      );
    }
    final seedsPerPack = (product.packSize ?? 1).toDouble();
    final inventory = parseInventory(state.inventory);
    final updated = <InventoryEntry>[];
    var found = false;
    for (final entry in inventory) {
      if (entry.itemId == product.id) {
        found = true;
        updated.add(
          InventoryEntry(
            itemId: entry.itemId,
            quantity: entry.quantity + 1,
            remainingUnits:
                (entry.remainingUnits ?? entry.quantity.toDouble()) +
                seedsPerPack,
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
          remainingUnits: seedsPerPack,
        ),
      );
    }
    return SeedshopResult(
      state: state.copyWith(
        wallet: debit.wallet,
        inventory: updated.map((e) => e.toJson()).toList(),
      ),
      succeeded: true,
    );
  }
}
