import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// Placement classification for a Growshop product (`D-066`).
enum EquipmentPlacementKind {
  /// Installs directly into a single equipment slot.
  installable,

  /// Installs across multiple equipment slots at once.
  multiSlotBundle,

  /// Consumable supply tracked via remaining units.
  consumable,

  /// Utility item kept in inventory or utility slot.
  utilityItem,

  /// Never installable into room equipment.
  nonInstallable,
}

/// Supported room equipment slot identifiers.
const Set<String> supportedEquipmentSlots = {
  'tent',
  'lamp',
  'exhaust',
  'carbon_filter',
  'circulation',
  'measurement',
  'timer',
  'security',
  'pot',
  'utility',
};

/// Product artwork integration state for an equipment mapping.
enum EquipmentVisualizationStatus {
  /// A real runtime manifest asset is assigned and validated separately.
  assetReady,

  /// The equipment is visible as a neutral placeholder until product art arrives.
  assetPending,

  /// The product is inventory/consumable-only and has no room visual.
  inventoryOnly,
}

/// Explicit placement, use-case and visualization mapping for one product.
final class EquipmentMappingEntry {
  /// Creates a validated placement mapping entry.
  EquipmentMappingEntry({
    required this.productId,
    required this.placementKind,
    required List<String> equipmentSlots,
    required this.maxInstalled,
    required this.consumableUnitType,
    required this.consumableUnitsPerPack,
    required this.mvpActive,
    required this.notes,
    required this.useCase,
    required this.runtimeAssetId,
    required this.visualizationStatus,
  }) : equipmentSlots = List<String>.unmodifiable(equipmentSlots);

  /// Parses one mapping entry from JSON.
  factory EquipmentMappingEntry.fromJson(Map<String, Object?> json) {
    final productId = _requiredText(json, 'product_id');
    final placementKind = _parsePlacementKind(
      _requiredText(json, 'placement_kind'),
    );
    final slots = readJsonStringArray(
      json['equipment_slots'],
      'equipment_slots',
    );
    for (final slot in slots) {
      if (!supportedEquipmentSlots.contains(slot)) {
        throw FormatException('Unsupported equipment slot "$slot".');
      }
    }
    final maxInstalled = json['max_installed'];
    final unitType = _requiredText(json, 'consumable_unit_type');
    final unitsPerPack = json['consumable_units_per_pack'];
    final mvpActive = json['mvp_active'];
    final notes = json['notes'];
    final useCase = json['use_case'];
    final runtimeAssetId = json['runtime_asset_id'];
    final visualizationStatus = json['visualization_status'];
    if (maxInstalled is! int ||
        maxInstalled < 0 ||
        unitsPerPack is! num ||
        !unitsPerPack.isFinite ||
        unitsPerPack < 0 ||
        mvpActive is! bool ||
        notes is! String ||
        (useCase != null && (useCase is! String || useCase.trim().isEmpty)) ||
        (runtimeAssetId != null &&
            (runtimeAssetId is! String || runtimeAssetId.trim().isEmpty)) ||
        (visualizationStatus != null && visualizationStatus is! String)) {
      throw FormatException('Invalid equipment mapping entry for $productId.');
    }
    return EquipmentMappingEntry(
      productId: productId,
      placementKind: placementKind,
      equipmentSlots: slots,
      maxInstalled: maxInstalled,
      consumableUnitType: unitType,
      consumableUnitsPerPack: unitsPerPack.toDouble(),
      mvpActive: mvpActive,
      notes: notes,
      useCase: (useCase as String?) ?? _defaultUseCase(placementKind, slots),
      runtimeAssetId: runtimeAssetId as String?,
      visualizationStatus: _parseVisualizationStatus(
        visualizationStatus as String? ??
            ((mvpActive && _isEquipable(placementKind, slots, maxInstalled))
                ? 'asset_pending'
                : 'inventory_only'),
      ),
    );
  }

  /// Exact Growshop product identifier.
  final String productId;

  /// Placement classification (`D-066`).
  final EquipmentPlacementKind placementKind;

  /// Target slots populated when equipped.
  final List<String> equipmentSlots;

  /// Maximum simultaneously installed units (for example, 3 for pots).
  final int maxInstalled;

  /// Unit label for consumables (`none`, `liters`, `ml`, `pieces`, `grows`).
  final String consumableUnitType;

  /// Material units granted per purchased pack.
  final double consumableUnitsPerPack;

  /// Whether this item is active in the MVP v1.0 Growshop.
  final bool mvpActive;

  /// Editorial classification note.
  final String notes;

  /// Stable gameplay purpose, independent from product display names.
  final String useCase;

  /// Optional exact runtime-manifest asset ID. Null until an approved sheet exists.
  final String? runtimeAssetId;

  /// Explicit image/placeholder/inventory presentation state.
  final EquipmentVisualizationStatus visualizationStatus;

  /// Whether this product can be equipped into at least one room slot.
  bool get isEquipable =>
      _isEquipable(placementKind, equipmentSlots, maxInstalled);

  /// True only when a validated runtime manifest asset has been assigned.
  bool get hasRuntimeAsset =>
      runtimeAssetId != null &&
      visualizationStatus == EquipmentVisualizationStatus.assetReady;
}

/// Versioned placement matrix covering every product in `growshop_catalog.json`.
final class GrowshopEquipmentMapping {
  /// Parses and validates `game_assets/runtime/data/growshop_equipment_mapping.json`.
  factory GrowshopEquipmentMapping.fromJson(Map<String, Object?> json) {
    final schemaVersion = _requiredText(json, 'schema_version');
    if (schemaVersion != '1.0.0' && schemaVersion != '1.1.0') {
      throw FormatException(
        'Unsupported equipment mapping schema version: $schemaVersion.',
      );
    }
    final rawDependencies = json['slot_dependencies'];
    final slotDependencies = <String, List<String>>{};
    if (rawDependencies != null) {
      if (rawDependencies is! List) {
        throw const FormatException('slot_dependencies must be a list.');
      }
      for (final raw in rawDependencies) {
        final dependency = readJsonObject(raw, 'slot dependency');
        final slot = _requiredText(dependency, 'slot');
        final required = readJsonStringArray(
          dependency['requires'],
          'slot dependency requires',
        );
        if (!supportedEquipmentSlots.contains(slot) ||
            required.isEmpty ||
            required.any((value) => !supportedEquipmentSlots.contains(value)) ||
            slotDependencies.containsKey(slot)) {
          throw FormatException('Invalid slot dependency for $slot.');
        }
        slotDependencies[slot] = List<String>.unmodifiable(required);
      }
    }
    final rawEntries = json['entries'];
    if (rawEntries is! List || rawEntries.isEmpty) {
      throw const FormatException('Equipment mapping must contain entries.');
    }
    final byId = <String, EquipmentMappingEntry>{};
    for (final raw in rawEntries) {
      final entry = EquipmentMappingEntry.fromJson(
        readJsonObject(raw, 'equipment mapping entry'),
      );
      if (byId.containsKey(entry.productId)) {
        throw FormatException(
          'Duplicate equipment mapping product_id: ${entry.productId}.',
        );
      }
      byId[entry.productId] = entry;
    }
    return GrowshopEquipmentMapping._(
      schemaVersion: schemaVersion,
      entriesById: byId,
      slotDependencies: slotDependencies,
    );
  }

  GrowshopEquipmentMapping._({
    required this.schemaVersion,
    required Map<String, EquipmentMappingEntry> entriesById,
    required Map<String, List<String>> slotDependencies,
  }) : slotDependencies = Map<String, List<String>>.unmodifiable(
         slotDependencies,
       ),
       _entriesById = Map<String, EquipmentMappingEntry>.unmodifiable(
         entriesById,
       );

  /// Mapping document schema version.
  final String schemaVersion;

  final Map<String, EquipmentMappingEntry> _entriesById;

  /// Slot dependencies that gate equipment visibility and activation.
  final Map<String, List<String>> slotDependencies;

  /// All mapping entries in source order.
  Iterable<EquipmentMappingEntry> get entries => _entriesById.values;

  /// Looks up the explicit mapping for [productId], or null when absent.
  EquipmentMappingEntry? entryFor(String productId) => _entriesById[productId];

  /// Verifies 1:1 coverage against every product in [catalog].
  List<String> validateAgainstCatalog(ProductCatalog catalog) {
    final errors = <String>[];
    final catalogIds = catalog.products.map((p) => p.id).toSet();
    for (final id in catalogIds) {
      if (!_entriesById.containsKey(id)) {
        errors.add('Missing equipment mapping for catalog product: $id.');
      }
    }
    for (final id in _entriesById.keys) {
      if (!catalogIds.contains(id)) {
        errors.add('Equipment mapping references unknown product: $id.');
      }
    }
    return List<String>.unmodifiable(errors);
  }

  /// Resolves installed slot IDs to their catalog-backed equipment entries.
  ///
  /// Unknown products and slot mismatches are omitted rather than assigned a
  /// guessed presentation. Multi-slot bundles may resolve in each declared slot.
  Map<String, EquipmentMappingEntry> resolveInstalledProducts(
    Map<String, String> installedBySlot,
  ) {
    final resolved = <String, EquipmentMappingEntry>{};
    for (final item in installedBySlot.entries) {
      final mapping = entryFor(item.value);
      final slot = item.key.startsWith('pot_') ? 'pot' : item.key;
      if (mapping == null || !mapping.equipmentSlots.contains(slot)) {
        continue;
      }
      resolved[item.key] = mapping;
    }
    return Map<String, EquipmentMappingEntry>.unmodifiable(resolved);
  }

  /// Validates product-art references against the approved runtime manifest.
  ///
  /// Pending artwork deliberately has no asset ID. A mapping may claim
  /// [EquipmentVisualizationStatus.assetReady] only when its exact ID exists
  /// in the manifest; this keeps product artwork optional without allowing
  /// guessed or stale asset references into the tent renderer.
  List<String> validateRuntimeAssets(Iterable<String> manifestAssetIds) {
    final knownAssetIds = manifestAssetIds.toSet();
    final errors = <String>[];
    for (final entry in _entriesById.values) {
      final assetId = entry.runtimeAssetId;
      if (entry.visualizationStatus ==
              EquipmentVisualizationStatus.assetReady &&
          assetId == null) {
        errors.add(
          'Product ${entry.productId} is asset_ready without runtime_asset_id.',
        );
        continue;
      }
      if (assetId == null) continue;
      if (entry.visualizationStatus !=
          EquipmentVisualizationStatus.assetReady) {
        errors.add(
          'Product ${entry.productId} assigns runtime_asset_id while '
          'visualization_status is ${entry.visualizationStatus.name}.',
        );
      }
      if (!knownAssetIds.contains(assetId)) {
        errors.add(
          'Product ${entry.productId} references unknown runtime asset: $assetId.',
        );
      }
    }
    return List<String>.unmodifiable(errors);
  }
}

/// Explicit MVP Tier-1 starter setup configuration (`D-064`).
final class StarterSetupConfig {
  /// Parses `game_assets/runtime/data/starter_setup.json`.
  factory StarterSetupConfig.fromJson(Map<String, Object?> json) {
    final schemaVersion = _requiredText(json, 'schema_version');
    if (schemaVersion != '1.0.0') {
      throw FormatException(
        'Unsupported starter setup schema version: $schemaVersion.',
      );
    }
    final startingCoins = json['starting_coins'];
    final maxSetupCost = json['max_setup_cost_coins'];
    final totalCost = json['total_cost_coins'];
    final rawItems = json['items'];
    if (startingCoins is! int ||
        maxSetupCost is! int ||
        totalCost is! int ||
        rawItems is! List ||
        rawItems.isEmpty) {
      throw const FormatException('Invalid starter_setup.json structure.');
    }
    final items = <StarterSetupItem>[];
    var computedCost = 0;
    for (final raw in rawItems) {
      final obj = readJsonObject(raw, 'starter setup item');
      final id = _requiredText(obj, 'product_id');
      final quantity = obj['quantity'];
      final price = obj['price_coins'];
      if (quantity is! int || quantity < 1 || price is! int || price < 0) {
        throw FormatException('Invalid starter setup item: $id.');
      }
      computedCost += quantity * price;
      items.add(
        StarterSetupItem(productId: id, quantity: quantity, priceCoins: price),
      );
    }
    if (computedCost != totalCost || totalCost > maxSetupCost) {
      throw const FormatException('Starter setup cost exceeds budget limit.');
    }
    return StarterSetupConfig._(
      schemaVersion: schemaVersion,
      startingCoins: startingCoins,
      maxSetupCostCoins: maxSetupCost,
      totalCostCoins: totalCost,
      items: items,
    );
  }

  StarterSetupConfig._({
    required this.schemaVersion,
    required this.startingCoins,
    required this.maxSetupCostCoins,
    required this.totalCostCoins,
    required List<StarterSetupItem> items,
  }) : items = List<StarterSetupItem>.unmodifiable(items);

  /// Document schema version.
  final String schemaVersion;

  /// Starting coin budget.
  final int startingCoins;

  /// Maximum allowed starter setup cost.
  final int maxSetupCostCoins;

  /// Total starter setup cost in coins.
  final int totalCostCoins;

  /// Starter items in order.
  final List<StarterSetupItem> items;

  /// Validates that all starter product IDs and prices match [catalog].
  List<String> validateAgainstCatalog(ProductCatalog catalog) {
    final errors = <String>[];
    for (final item in items) {
      final product = catalog.productById(item.productId);
      if (product == null) {
        errors.add('Unknown starter product: ${item.productId}.');
      } else if (product.priceCoins != item.priceCoins) {
        errors.add('Price mismatch for starter product: ${item.productId}.');
      }
    }
    return List<String>.unmodifiable(errors);
  }
}

/// One line item in [StarterSetupConfig].
final class StarterSetupItem {
  /// Creates a starter setup item.
  const StarterSetupItem({
    required this.productId,
    required this.quantity,
    required this.priceCoins,
  });

  /// Growshop product ID.
  final String productId;

  /// Required quantity.
  final int quantity;

  /// Expected coin price per unit.
  final int priceCoins;
}

bool _isEquipable(
  EquipmentPlacementKind placementKind,
  List<String> equipmentSlots,
  int maxInstalled,
) {
  if (placementKind == EquipmentPlacementKind.nonInstallable) return false;
  if (placementKind == EquipmentPlacementKind.installable ||
      placementKind == EquipmentPlacementKind.multiSlotBundle) {
    return equipmentSlots.isNotEmpty && maxInstalled > 0;
  }
  return equipmentSlots.any((slot) => slot != 'utility') && maxInstalled > 0;
}

String _defaultUseCase(
  EquipmentPlacementKind placementKind,
  List<String> slots,
) {
  if (slots.contains('exhaust') ||
      slots.contains('carbon_filter') ||
      slots.contains('circulation')) {
    return 'air_management';
  }
  if (slots.contains('tent')) return 'grow_space';
  if (slots.contains('lamp')) return 'lighting';
  if (slots.contains('measurement')) return 'climate_measurement';
  if (slots.contains('timer')) return 'automation';
  if (slots.contains('security')) return 'security';
  if (slots.contains('pot')) return 'plant_container';
  if (placementKind == EquipmentPlacementKind.consumable &&
      slots.every((slot) => slot == 'utility')) {
    return 'consumable_supply';
  }
  if (slots.contains('utility')) return 'utility';
  return placementKind == EquipmentPlacementKind.nonInstallable
      ? 'inventory_only'
      : 'consumable_supply';
}

EquipmentVisualizationStatus _parseVisualizationStatus(String value) =>
    switch (value) {
      'asset_ready' => EquipmentVisualizationStatus.assetReady,
      'asset_pending' => EquipmentVisualizationStatus.assetPending,
      'inventory_only' => EquipmentVisualizationStatus.inventoryOnly,
      _ => throw FormatException('Unknown visualization_status: $value.'),
    };

EquipmentPlacementKind _parsePlacementKind(String value) => switch (value) {
  'installable' => EquipmentPlacementKind.installable,
  'multi_slot_bundle' => EquipmentPlacementKind.multiSlotBundle,
  'consumable' => EquipmentPlacementKind.consumable,
  'utility_item' => EquipmentPlacementKind.utilityItem,
  'non_installable' => EquipmentPlacementKind.nonInstallable,
  _ => throw FormatException('Unknown placement_kind: $value.'),
};

String _requiredText(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing required string field: $key.');
  }
  return value;
}
