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
      products.add(ProductCatalogProduct._(id, unlockAnyOf, productJson));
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

/// One product entry with typed unlock references and lossless raw data.
final class ProductCatalogProduct {
  ProductCatalogProduct._(
    this.id,
    List<String> unlockAnyOf,
    Map<String, Object?> raw,
  ) : unlockAnyOf = List.unmodifiable(unlockAnyOf),
      rawData = freezeJsonObject(raw);

  /// Stable product identifier.
  final String id;

  /// Unit IDs; a product is eligible when any one of these is completed.
  final List<String> unlockAnyOf;

  /// Complete immutable product record, including domain-specific fields.
  final Map<String, Object?> rawData;

  /// Whether any declared Academy unlock requirement has been completed.
  ///
  /// This models the source catalogue's `unlock_any_of` OR semantics only;
  /// callers remain responsible for deciding which IDs count as completed.
  bool isUnlockedBy(Set<String> completedUnlockIds) =>
      unlockAnyOf.any(completedUnlockIds.contains);

  /// Product kind in Seedshop catalogues, such as seeds or clone.
  String? get unitType =>
      rawData['unit_type'] is String ? rawData['unit_type']! as String : null;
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
