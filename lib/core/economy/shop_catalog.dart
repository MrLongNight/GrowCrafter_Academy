import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// One virtual item in the local MVP shop catalogue.
final class ShopItem {
  /// Restores and validates one catalogue item.
  factory ShopItem.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final categoryId = json['categoryId'];
    final nameKey = json['nameKey'];
    final basePrice = json['basePrice'];
    final starterSetup = json['starterSetup'];

    if (id is! String || !_isStableIdentifier(id)) {
      throw const FormatException('Invalid shop item ID.');
    }
    if (categoryId is! String || !_isStableIdentifier(categoryId)) {
      throw const FormatException('Invalid shop category ID.');
    }
    if (nameKey is! String || nameKey.trim().isEmpty) {
      throw const FormatException('Invalid shop item name key.');
    }
    if (basePrice is! int || basePrice <= 0) {
      throw const FormatException('Invalid shop item base price.');
    }
    if (starterSetup is! bool) {
      throw const FormatException('Invalid starter setup flag.');
    }

    return ShopItem._(
      id: id,
      categoryId: categoryId,
      nameKey: nameKey,
      basePrice: basePrice,
      starterSetup: starterSetup,
      specs: readJsonObject(json['specs'], 'shop item specs'),
      additionalFields: jsonAdditionalFields(json, const {
        'id',
        'categoryId',
        'nameKey',
        'basePrice',
        'starterSetup',
        'specs',
      }),
    );
  }

  ShopItem._({
    required this.id,
    required this.categoryId,
    required this.nameKey,
    required this.basePrice,
    required this.starterSetup,
    required Map<String, Object?> specs,
    required Map<String, Object?> additionalFields,
  }) : specs = freezeJsonObject(specs),
       additionalFields = freezeJsonObject(additionalFields);

  /// Stable identifier used by inventory and equipment references.
  final String id;

  /// Course category that must be unlocked before this item is available.
  final String categoryId;

  /// ARB key used by the UI to localize the item name.
  final String nameKey;

  /// Positive whole-coin price without discounts or rotations.
  final int basePrice;

  /// Whether this item belongs to the mandatory initial equipment set.
  final bool starterSetup;

  /// Immutable, item-specific virtual equipment or seed data.
  final Map<String, Object?> specs;

  /// Unknown optional fields retained for catalogue forward compatibility.
  final Map<String, Object?> additionalFields;

  /// Serializes the item to JSON-compatible collections.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'id': id,
    'categoryId': categoryId,
    'nameKey': nameKey,
    'basePrice': basePrice,
    'starterSetup': starterSetup,
    'specs': copyJsonObject(specs),
  };
}

/// Validated, versioned collection of all virtual MVP shop items.
final class ShopCatalog {
  /// Current supported catalogue schema.
  static const int schemaVersion = 1;

  /// Restores a validated catalogue from JSON.
  factory ShopCatalog.fromJson(Map<String, Object?> json) {
    if (json['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unsupported shop catalogue schema.');
    }
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('Invalid shop catalogue items array.');
    }

    final items = <ShopItem>[];
    final ids = <String>{};
    for (final rawItem in rawItems) {
      final item = ShopItem.fromJson(
        readJsonObject(rawItem, 'shop catalogue item'),
      );
      if (!ids.add(item.id)) {
        throw FormatException('Duplicate shop item ID: ' + item.id + '.');
      }
      items.add(item);
    }
    if (items.isEmpty) {
      throw const FormatException('Shop catalogue must not be empty.');
    }

    return ShopCatalog._(
      items: items,
      additionalFields: jsonAdditionalFields(json, const {
        'schemaVersion',
        'items',
      }),
    );
  }

  ShopCatalog._({
    required List<ShopItem> items,
    required Map<String, Object?> additionalFields,
  }) : items = List<ShopItem>.unmodifiable(items),
       additionalFields = freezeJsonObject(additionalFields);

  /// Immutable shop item list in catalogue order.
  final List<ShopItem> items;

  /// Unknown optional root fields retained for forward compatibility.
  final Map<String, Object?> additionalFields;

  /// Sum of prices for all items marked as the mandatory starter setup.
  int get starterSetupTotal => items
      .where((item) => item.starterSetup)
      .fold(0, (total, item) => total + item.basePrice);

  /// Finds an item by its stable identifier.
  ShopItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Checks that catalogue categories exactly cover the course unlock map.
  List<String> validateAgainstUnlockMap(CourseUnlockMap unlockMap) {
    final expected = unlockMap.partToCategory.values.toSet();
    final actual = items.map((item) => item.categoryId).toSet();
    final errors = <String>[];
    if (expected.difference(actual).isNotEmpty) {
      errors.add('Shop catalogue is missing mapped course categories.');
    }
    if (actual.difference(expected).isNotEmpty) {
      errors.add('Shop catalogue contains unmapped categories.');
    }
    return List<String>.unmodifiable(errors);
  }

  /// Serializes the catalogue to JSON-compatible collections.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'schemaVersion': schemaVersion,
    'items': items.map((item) => item.toJson()).toList(),
  };
}

bool _isStableIdentifier(String value) =>
    RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);
