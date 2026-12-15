import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/shop_service.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _equipableItemIds = <String>{
  'grow_tent',
  'led_lamp',
  'exhaust_fan',
  'carbon_filter',
  'circulation_fan',
  'thermo_hygrometer',
  'timer',
  'tent_lock',
  'fabric_pot',
  'watering_can',
  'pruning_scissors',
  'drying_net',
  'storage_jars',
  'precision_scale',
  'lockable_box',
};

/// Shop catalogue and persistent inventory backed by the existing economy.
class ShopScreen extends ConsumerStatefulWidget {
  /// Creates the shop screen with its navigation callback.
  const ShopScreen({required this.onBack, super.key});

  /// Returns to the Academy dashboard.
  final VoidCallback onBack;

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen>
    with SingleTickerProviderStateMixin {
  late final Future<_ShopData> _shopData = _loadShopData();
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );
  String? _selectedCategory;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<_ShopData> _loadShopData() async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString('assets/data/catalog.json'),
    ) as Map<String, Object?>;
    final unlockJson = jsonDecode(
      await rootBundle.loadString('assets/data/course_unlock_map.json'),
    ) as Map<String, Object?>;
    return _ShopData(
      catalog: ShopCatalog.fromJson(catalogJson),
      unlockMap: CourseUnlockMap.fromJson(unlockJson),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('shop-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(_t(context, 'Growshop', 'Grow shop')),
        actions: [
          if (game != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.toll_outlined, size: 18),
                  label: Text(l10n.academy_shell_coins(game.wallet.coins)),
                ),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              key: const Key('shop-catalog-tab'),
              icon: const Icon(Icons.storefront_outlined),
              text: _t(context, 'Katalog', 'Catalogue'),
            ),
            Tab(
              key: const Key('shop-inventory-tab'),
              icon: const Icon(Icons.inventory_2_outlined),
              text: _t(context, 'Inventar', 'Inventory'),
            ),
          ],
        ),
      ),
      body: game == null
          ? Center(
              child: Text(
                _t(context, 'Spielstand wird geladen.', 'Loading game state.'),
              ),
            )
          : FutureBuilder<_ShopData>(
              future: _shopData,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ShopMessage(
                    icon: Icons.error_outline,
                    message: _t(
                      context,
                      'Der Shop-Katalog konnte nicht geladen werden.',
                      'The shop catalogue could not be loaded.',
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.requireData;
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCatalogue(data, game),
                    _buildInventory(data, game),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildCatalogue(_ShopData data, GameState game) {
    final categories =
        data.catalog.items.map((item) => item.categoryId).toSet().toList()
          ..sort();
    final selected = categories.contains(_selectedCategory)
        ? _selectedCategory!
        : categories.first;
    final items = data.catalog.items
        .where((item) => item.categoryId == selected)
        .toList();
    final unlocked = game.unlocks.categories.toSet().contains(selected);
    String? partId;
    for (final entry in data.unlockMap.partToCategory.entries) {
      if (entry.value == selected) {
        partId = entry.key;
        break;
      }
    }
    final partNumber = partId == null
        ? null
        : int.tryParse(partId.replaceFirst('part_', ''));

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        return CustomScrollView(
          key: const Key('shop-catalogue'),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  _t(
                    context,
                    'Ausrüstung und Verbrauchsmaterial für deinen Grow.',
                    'Equipment and supplies for your grow.',
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final category in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('shop-category-$category'),
                          label: Text(_categoryName(context, category)),
                          selected: category == selected,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!unlocked)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Card(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: Text(
                        partNumber == null
                            ? _t(
                                context,
                                'Kategorie gesperrt',
                                'Category locked',
                              )
                            : _t(
                                context,
                                'Kursteil $partNumber abschließen',
                                'Complete course part $partNumber',
                              ),
                      ),
                      subtitle: Text(
                        _t(
                          context,
                          'Schließe den zugehörigen Teil von Indoor Basics ab, um diese Artikel freizuschalten.',
                          'Complete the matching Indoor Basics course part to unlock these items.',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 230,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _ShopItemCard(
                    item: items[index],
                    data: data,
                    game: game,
                    onBuy: () => _confirmPurchase(items[index]),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInventory(_ShopData data, GameState game) {
    final inventory = parseInventory(game.inventory);
    final equippedIds = <String>{
      if (game.room.tent != null) game.room.tent!,
      ...game.room.equipment.items.keys,
    }.toList()..sort();

    if (inventory.isEmpty && equippedIds.isEmpty) {
      return _ShopMessage(
        icon: Icons.inventory_2_outlined,
        message: _t(
          context,
          'Dein Inventar ist noch leer. Kaufe Artikel im Katalog.',
          'Your inventory is empty. Purchase items from the catalogue.',
        ),
      );
    }

    return ListView(
      key: const Key('shop-inventory'),
      padding: const EdgeInsets.all(16),
      children: [
        if (equippedIds.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _t(context, 'Platziert', 'Installed equipment'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final itemId in equippedIds)
            if (data.catalog.itemById(itemId) case final item?)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Icon(_itemIcon(item.id))),
                  title: Text(_itemName(context, item)),
                  subtitle: Text(
                    _t(
                      context,
                      'Im Grow-Raum platziert',
                      'Placed in the grow room',
                    ),
                  ),
                  trailing: const Icon(Icons.check_circle_outline),
                ),
              ),
          const SizedBox(height: 12),
        ],
        if (inventory.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _t(
                context,
                'Keine weiteren Artikel im Inventar.',
                'No additional items in inventory.',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else ...[
          Text(
            _t(context, 'Nicht platzierte Artikel', 'Items in inventory'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final entry in inventory)
            _inventoryEntry(data, entry, equippedIds.toSet()),
        ],
      ],
    );
  }

  Widget _inventoryEntry(
    _ShopData data,
    InventoryEntry entry,
    Set<String> equippedIds,
  ) {
    final item = data.catalog.itemById(entry.itemId);
    if (item == null) {
      return ListTile(
        title: Text(entry.itemId),
        subtitle: Text(
          _t(context, 'Unbekannter Katalogeintrag', 'Unknown catalogue item'),
        ),
      );
    }
    final installed = equippedIds.contains(item.id);
    final canEquip = _equipableItemIds.contains(item.id) && !installed;
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Icon(_itemIcon(item.id))),
        title: Text(_itemName(context, item)),
        subtitle: Text(
          [
            _t(
              context,
              'Menge: ${entry.quantity}',
              'Quantity: ${entry.quantity}',
            ),
            if (entry.remainingUnits != null)
              _t(
                context,
                'Restmenge: ${_formatNumber(entry.remainingUnits!)}',
                'Remaining: ${_formatNumber(entry.remainingUnits!)}',
              ),
            if (installed) _t(context, 'Installiert', 'Installed'),
          ].join(' · '),
        ),
        trailing: canEquip
            ? FilledButton.tonal(
                key: Key('shop-equip-${item.id}'),
                onPressed: () => _equip(item, data.catalog),
                child: Text(_t(context, 'Platzieren', 'Place')),
              )
            : installed
            ? const Icon(Icons.check_circle_outline)
            : null,
      ),
    );
  }

  Future<void> _confirmPurchase(ShopItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t(context, 'Kauf bestätigen', 'Confirm purchase')),
        content: Text(
          _t(
            context,
            '${_itemName(context, item)} für ${item.basePrice} Coins kaufen?',
            'Buy ${_itemName(context, item)} for ${item.basePrice} coins?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_t(context, 'Abbrechen', 'Cancel')),
          ),
          FilledButton(
            key: const Key('shop-confirm-purchase'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_t(context, 'Kaufen', 'Purchase')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final result = ShopService.purchase(
      itemId: item.id,
      catalog: (await _shopData).catalog,
      state: current,
      atUtc: ref.read(clockProvider).nowUtc(),
    );
    if (!mounted) return;
    if (result is ShopPurchaseApplied) {
      session.currentState = result.state;
      session.scheduleSave();
      _showMessage(
        _t(
          context,
          '${_itemName(context, item)} wurde ins Inventar gelegt.',
          '${_itemName(context, item)} was added to your inventory.',
        ),
      );
    } else if (result is ShopPurchaseRejected) {
      _showMessage(_purchaseFailure(result.reason));
    }
  }

  void _equip(ShopItem item, ShopCatalog catalog) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final result = ShopService.equipItem(
      itemId: item.id,
      catalog: catalog,
      state: current,
    );
    if (result is ShopEquipApplied) {
      session.currentState = result.state;
      session.scheduleSave();
      _showMessage(
        _t(
          context,
          '${_itemName(context, item)} wurde platziert.',
          '${_itemName(context, item)} was placed.',
        ),
      );
    } else if (result is ShopEquipRejected) {
      _showMessage(_equipFailure(result.reason));
    }
  }

  String _purchaseFailure(ShopPurchaseFailure reason) => switch (reason) {
    ShopPurchaseFailure.unknownItem => _t(
      context,
      'Artikel nicht gefunden.',
      'Item not found.',
    ),
    ShopPurchaseFailure.categoryLocked => _t(
      context,
      'Schließe zuerst den Kursteil ab.',
      'Complete the course part first.',
    ),
    ShopPurchaseFailure.insufficientCoins => _t(
      context,
      'Du hast nicht genügend Coins.',
      'You do not have enough coins.',
    ),
  };

  String _equipFailure(ShopEquipFailure reason) => switch (reason) {
    ShopEquipFailure.notOwned => _t(
      context,
      'Der Artikel ist nicht im Inventar.',
      'This item is not in your inventory.',
    ),
    ShopEquipFailure.alreadyEquipped => _t(
      context,
      'Der Artikel ist bereits platziert.',
      'This item is already placed.',
    ),
    ShopEquipFailure.notEquipment => _t(
      context,
      'Dieser Artikel kann nicht platziert werden.',
      'This item cannot be placed.',
    ),
    ShopEquipFailure.slotOccupied => _t(
      context,
      'Der passende Platz ist bereits belegt.',
      'The matching slot is already occupied.',
    ),
  };

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ShopData {
  const _ShopData({required this.catalog, required this.unlockMap});

  final ShopCatalog catalog;
  final CourseUnlockMap unlockMap;
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.data,
    required this.game,
    required this.onBuy,
  });

  final ShopItem item;
  final _ShopData data;
  final GameState game;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final unlocked = game.unlocks.categories.contains(item.categoryId);
    final availability = ShopService.canBuy(
      itemId: item.id,
      catalog: data.catalog,
      unlockState: CourseUnlockState(
        unlockedCategoryIds: game.unlocks.categories.toSet(),
      ),
      wallet: game.wallet,
    );
    final owned = parseInventory(game.inventory)
        .where((entry) => entry.itemId == item.id)
        .fold(0, (total, entry) => total + entry.quantity);
    final specs = item.specs.entries
        .map(
          (entry) =>
              '${_specName(context, entry.key)}: ${_specValue(entry.value)}',
        )
        .join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Icon(_itemIcon(item.id))),
                const Spacer(),
                if (!unlocked)
                  const Icon(Icons.lock_outline, size: 18)
                else if (owned > 0)
                  Chip(
                    label: Text(
                      _t(context, 'Im Inventar: $owned', 'Owned: $owned'),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _itemName(context, item),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                specs.isEmpty
                    ? _t(
                        context,
                        'Keine weiteren Angaben',
                        'No further details',
                      )
                    : specs,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Row(
              children: [
                Icon(
                  Icons.toll_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.academy_shell_coins(
                      item.basePrice,
                    ),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                FilledButton(
                  key: Key('shop-buy-${item.id}'),
                  onPressed: availability == ShopAvailability.available
                      ? onBuy
                      : null,
                  child: Text(
                    availability == ShopAvailability.insufficientCoins
                        ? _t(context, 'Zu teuer', 'Too expensive')
                        : _t(context, 'Kaufen', 'Buy'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopMessage extends StatelessWidget {
  const _ShopMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;

String _categoryName(BuildContext context, String id) => switch (id) {
  'genetics' => _t(context, 'Samen & Genetik', 'Seeds & genetics'),
  'substrate_pots' => _t(context, 'Substrat & Töpfe', 'Substrate & pots'),
  'lighting' => _t(context, 'Beleuchtung', 'Lighting'),
  'climate_tent' => _t(context, 'Zelt & Klima', 'Tent & climate'),
  'watering' => _t(context, 'Bewässerung', 'Watering'),
  'nutrients' => _t(context, 'Nährstoffe', 'Nutrients'),
  'harvest_post_harvest' => _t(
    context,
    'Ernte & Nachernte',
    'Harvest & post-harvest',
  ),
  _ => id,
};

String _itemName(BuildContext context, ShopItem item) {
  final names = <String, List<String>>{
    'grow_tent': ['Grow-Zelt', 'Grow tent'],
    'led_lamp': ['LED-Lampe', 'LED lamp'],
    'exhaust_fan': ['Abluftventilator', 'Exhaust fan'],
    'carbon_filter': ['Aktivkohlefilter', 'Carbon filter'],
    'circulation_fan': ['Umluftventilator', 'Circulation fan'],
    'thermo_hygrometer': ['Thermo-Hygrometer', 'Thermo-hygrometer'],
    'timer': ['Zeitschaltuhr', 'Timer'],
    'tent_lock': ['Zeltschloss', 'Tent lock'],
    'fabric_pot': ['Stofftopf', 'Fabric pot'],
    'substrate_mix': ['Substratmischung', 'Substrate mix'],
    'watering_can': ['Gießkanne', 'Watering can'],
    'nutrient_set': ['Nährstoff-Set', 'Nutrient set'],
    'pruning_scissors': ['Ernteschere', 'Pruning scissors'],
    'drying_net': ['Trockennetz', 'Drying net'],
    'storage_jars': ['Vorratsgläser', 'Storage jars'],
    'precision_scale': ['Feinwaage', 'Precision scale'],
    'lockable_box': ['Abschließbare Box', 'Lockable box'],
    'amber_drift_seed_pack': [
      'Amber Drift – Samenpackung',
      'Amber Drift seed pack',
    ],
    'cloudberry_fable_seed_pack': [
      'Cloudberry Fable – Samenpackung',
      'Cloudberry Fable seed pack',
    ],
    'copper_comet_seed_pack': [
      'Copper Comet – Samenpackung',
      'Copper Comet seed pack',
    ],
    'velvet_orbit_seed_pack': [
      'Velvet Orbit – Samenpackung',
      'Velvet Orbit seed pack',
    ],
    'silver_meadow_seed_pack': [
      'Silver Meadow – Samenpackung',
      'Silver Meadow seed pack',
    ],
    'night_market_seed_pack': [
      'Night Market – Samenpackung',
      'Night Market seed pack',
    ],
  };
  final values = names[item.id];
  if (values == null) return item.nameKey;
  return Localizations.localeOf(context).languageCode == 'de'
      ? values[0]
      : values[1];
}

String _specName(BuildContext context, String key) => switch (key) {
  'plantSlots' => _t(context, 'Pflanzplätze', 'Plant slots'),
  'sizeClass' => _t(context, 'Größe', 'Size'),
  'tier' => _t(context, 'Stufe', 'Tier'),
  'dimmable' => _t(context, 'Dimmbar', 'Dimmable'),
  'controllerReady' => _t(context, 'Controller-kompatibel', 'Controller-ready'),
  'compatibleFanTier' => _t(
    context,
    'Passende Lüfterstufe',
    'Compatible fan tier',
  ),
  'speedSteps' => _t(context, 'Stufen', 'Speed steps'),
  'measuresTemperature' => _t(
    context,
    'Temperaturmessung',
    'Temperature sensing',
  ),
  'measuresHumidity' => _t(context, 'Feuchtemessung', 'Humidity sensing'),
  'scheduleSlots' => _t(context, 'Zeitpläne', 'Schedule slots'),
  'lockType' => _t(context, 'Schlossart', 'Lock type'),
  'capacityLiters' => _t(context, 'Fassungsvermögen (l)', 'Capacity (l)'),
  'volumeLiters' => _t(context, 'Volumen (l)', 'Volume (l)'),
  'substrateType' => _t(context, 'Substrattyp', 'Substrate type'),
  'containsGrowthBlend' => _t(context, 'Wachstumsdünger', 'Growth blend'),
  'containsBloomBlend' => _t(context, 'Blütedünger', 'Bloom blend'),
  'layers' => _t(context, 'Ebenen', 'Layers'),
  'capacityUnits' => _t(context, 'Kapazität', 'Capacity'),
  'precisionGrams' => _t(context, 'Genauigkeit (g)', 'Precision (g)'),
  'lockable' => _t(context, 'Abschließbar', 'Lockable'),
  'strainId' => _t(context, 'Genetik', 'Genetics'),
  'packCount' => _t(context, 'Samen pro Packung', 'Seeds per pack'),
  'priceTier' => _t(context, 'Preisklasse', 'Price tier'),
  _ => key,
};

String _specValue(Object? value) {
  if (value is bool) return value ? '✓' : '–';
  return value.toString();
}

String _formatNumber(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);

IconData _itemIcon(String id) => switch (id) {
  'grow_tent' => Icons.home_work_outlined,
  'led_lamp' || 'timer' => Icons.lightbulb_outline,
  'exhaust_fan' || 'circulation_fan' || 'carbon_filter' => Icons.air,
  'thermo_hygrometer' => Icons.thermostat_outlined,
  'fabric_pot' || 'substrate_mix' => Icons.yard_outlined,
  'watering_can' => Icons.water_drop_outlined,
  'nutrient_set' => Icons.science_outlined,
  'pruning_scissors' || 'precision_scale' => Icons.build_outlined,
  'drying_net' ||
  'storage_jars' ||
  'lockable_box' => Icons.inventory_2_outlined,
  _ => Icons.eco_outlined,
};
