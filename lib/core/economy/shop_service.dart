import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';

/// Non-mutating result of checking whether a shop item can be purchased.
enum ShopAvailability {
  /// Item exists, its category is unlocked and the wallet can cover its price.
  available,

  /// The requested identifier is not present in the approved local catalogue.
  unknownItem,

  /// The item exists but its course category has not been unlocked.
  categoryLocked,

  /// The category is unlocked but the wallet balance is too low.
  insufficientCoins,
}

/// Applies MVP shop availability rules without performing a purchase.
abstract final class ShopService {
  /// Checks catalogue membership, course unlock and wallet affordability.
  ///
  /// The method never spends coins or changes unlock state. Purchase and
  /// inventory mutation are implemented separately in task M7.4.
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
}
