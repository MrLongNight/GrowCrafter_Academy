import 'package:growcrafter_academy/core/state/json_value.dart';

/// Read-only parser for the separate Growshop and Seedshop product assets.
///
/// Product-specific fields remain in [ProductCatalogProduct.rawData] so later
/// domain adapters can map them without discarding simulation or genetics data.
final class ProductCatalog {
  /// Restores and validates one external shop catalogue.
  factory ProductCatalog.fromJson(Map<String, Object?> json) {
    final schemaVersion = _requiredString(json, 'schema_version');
    if (!const {'1.0.0', '1.1.0'}.contains(schemaVersion)) {
      throw FormatException(
        'Unsupported product-catalog schema version: $schemaVersion.',
      );
    }
    final shopId = _requiredString(json, 'shop_id');
    final shopName = _requiredString(json, 'shop_name');
    final rawProducts = json['products'];
    if (rawProducts is! List || rawProducts.isEmpty) {
      throw const FormatException('Product catalogue must contain products.');
    }

    final rawBrands = json['brands'];
    final rawBreeders = json['breeders'];
    if (rawBrands == null && rawBreeders == null) {
      throw const FormatException(
        'Product catalogue requires brands or breeders.',
      );
    }
    final brands = _readEntities(rawBrands, 'brands', 'brand_id');
    final breeders = _readEntities(rawBreeders, 'breeders', 'breeder_id');
    if (brands.isEmpty && breeders.isEmpty) {
      throw const FormatException(
        'Product catalogue requires at least one brand or breeder.',
      );
    }
    final products = <ProductCatalogProduct>[];
    final productIds = <String>{};
    for (final rawProduct in rawProducts) {
      final productJson = readJsonObject(rawProduct, 'catalogue product');
      final id = _requiredString(productJson, 'id');
      final unlockAnyOf = readJsonStringArray(
        productJson['unlock_any_of'],
        'product unlock_any_of',
      );
      if (!productIds.add(id) ||
          unlockAnyOf.isEmpty ||
          unlockAnyOf.any((unitId) => unitId.trim().isEmpty)) {
        throw FormatException('Invalid or duplicate catalogue product: $id.');
      }
      final brandId = productJson['brand_id'];
      final breederId = productJson['breeder_id'];
      if (brandId != null &&
          (brandId is! String || !brands.containsKey(brandId))) {
        throw FormatException('Product $id references an unknown brand.');
      }
      if (breederId != null &&
          (breederId is! String || !breeders.containsKey(breederId))) {
        throw FormatException('Product $id references an unknown breeder.');
      }
      if (brands.isNotEmpty && brandId == null) {
        throw FormatException('Product $id is missing its brand reference.');
      }
      if (breeders.isNotEmpty && breederId == null) {
        throw FormatException('Product $id is missing its breeder reference.');
      }
      final priceCoins = productJson['price_coins'];
      if (priceCoins is! int || priceCoins < 0) {
        throw FormatException('Product $id has an invalid price_coins value.');
      }
      products.add(
        ProductCatalogProduct._(id, unlockAnyOf, priceCoins, productJson),
      );
    }

    return ProductCatalog._(
      schemaVersion: schemaVersion,
      shopId: shopId,
      shopName: shopName,
      brands: brands.values.toList(),
      breeders: breeders.values.toList(),
      products: products,
      rawJson: json,
    );
  }

  ProductCatalog._({
    required this.schemaVersion,
    required this.shopId,
    required this.shopName,
    required List<Map<String, Object?>> brands,
    required List<Map<String, Object?>> breeders,
    required List<ProductCatalogProduct> products,
    required Map<String, Object?> rawJson,
  }) : brands = List.unmodifiable(brands.map(freezeJsonObject)),
       breeders = List.unmodifiable(breeders.map(freezeJsonObject)),
       products = List.unmodifiable(products),
       _rawJson = freezeJsonObject(rawJson);

  /// Source schema version.
  final String schemaVersion;

  /// Stable shop identifier (for example, S01_growshop).
  final String shopId;

  /// Display name supplied by the source asset.
  final String shopName;

  /// Brand metadata for a Growshop catalogue.
  final List<Map<String, Object?>> brands;

  /// Breeder metadata for a Seedshop catalogue.
  final List<Map<String, Object?>> breeders;

  /// Products in source order.
  final List<ProductCatalogProduct> products;

  final Map<String, Object?> _rawJson;

  /// Finds a product by its stable identifier.
  ProductCatalogProduct? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// Validates every product's OR-unlock references against known Academy unlock IDs.
  List<String> validateUnlockReferences(Set<String> knownUnlockIds) {
    final errors = <String>[];
    for (final product in products) {
      final unknown = product.unlockAnyOf.where(
        (unitId) => !knownUnlockIds.contains(unitId),
      );
      if (unknown.isNotEmpty) {
        errors.add(
          'Product ${product.id} references unknown unlock IDs: '
          '${unknown.join(', ')}.',
        );
      }
    }
    return List.unmodifiable(errors);
  }

  /// Returns a deep copy of the complete source document.
  Map<String, Object?> toJson() => copyJsonObject(_rawJson);
}

/// Alias for [ProductCatalogProduct] used by runtime shop services.
typedef ProductCatalogEntry = ProductCatalogProduct;

/// One product entry with typed unlock references and lossless raw data.
final class ProductCatalogProduct {
  ProductCatalogProduct._(
    this.id,
    List<String> unlockAnyOf,
    this.priceCoins,
    Map<String, Object?> raw,
  ) : unlockAnyOf = List.unmodifiable(unlockAnyOf),
      rawData = freezeJsonObject(raw);

  /// Stable product identifier.
  final String id;

  /// Unit IDs; a product is eligible when any one of these is completed.
  final List<String> unlockAnyOf;

  /// Sole operative in-game purchase price in whole coins (`price_coins`, D-063).
  final int priceCoins;

  /// Complete immutable product record, including domain-specific fields.
  final Map<String, Object?> rawData;

  /// Whether any declared Academy unlock requirement has been completed.
  ///
  /// This models the source catalogue's `unlock_any_of` OR semantics only;
  /// callers remain responsible for deciding which IDs count as completed.
  bool isUnlockedBy(Set<String> completedUnlockIds) =>
      unlockAnyOf.isEmpty || unlockAnyOf.any(completedUnlockIds.contains);

  /// Source product display name.
  String get name =>
      rawData['name'] is String ? rawData['name']! as String : id;

  /// Growshop category identifier, if present.
  String? get category =>
      rawData['category'] is String ? rawData['category']! as String : null;

  /// Growshop subcategory identifier, if present.
  String? get subcategory => rawData['subcategory'] is String
      ? rawData['subcategory']! as String
      : null;

  /// Tier level (1..3).
  int get tier => rawData['tier'] is int ? rawData['tier']! as int : 1;

  /// Tier slot label (for example, budget_pick).
  String? get tierSlot =>
      rawData['tier_slot'] is String ? rawData['tier_slot']! as String : null;

  /// Growshop brand identifier, if present.
  String? get brandId =>
      rawData['brand_id'] is String ? rawData['brand_id']! as String : null;

  /// Seedshop breeder identifier, if present.
  String? get breederId =>
      rawData['breeder_id'] is String ? rawData['breeder_id']! as String : null;

  /// Editorial reference price in EUR (`price_eur`); never used for purchases.
  int? get editorialPriceEur =>
      rawData['price_eur'] is int ? rawData['price_eur']! as int : null;

  /// Product kind in Seedshop catalogues, such as seeds or clone.
  String? get unitType =>
      rawData['unit_type'] is String ? rawData['unit_type']! as String : null;

  /// Pack size for Seedshop items, if defined.
  int? get packSize =>
      rawData['pack_size'] is int ? rawData['pack_size']! as int : null;

  /// Whether the source catalogue flags this product as consumable.
  bool get isConsumable => rawData['consumable'] == true;

  /// Simulation statistics map for Growshop items.
  Map<String, Object?> get simStats =>
      rawData['sim_stats'] is Map<String, Object?>
      ? rawData['sim_stats']! as Map<String, Object?>
      : const {};

  /// Agronomic specification map for Seedshop items.
  Map<String, Object?> get agronomicSpecs =>
      rawData['agronomic_specs'] is Map<String, Object?>
      ? rawData['agronomic_specs']! as Map<String, Object?>
      : const {};
}

Map<String, Map<String, Object?>> _readEntities(
  Object? value,
  String field,
  String idField,
) {
  if (value == null) return const {};
  if (value is! List) throw FormatException('Invalid $field array.');
  final result = <String, Map<String, Object?>>{};
  for (final rawEntity in value) {
    final entity = readJsonObject(rawEntity, field);
    final id = _requiredString(entity, idField);
    if (result.containsKey(id)) {
      throw FormatException('Duplicate $field identifier: $id.');
    }
    result[id] = entity;
  }
  return result;
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid product-catalog field: $key.');
  }
  return value;
}
