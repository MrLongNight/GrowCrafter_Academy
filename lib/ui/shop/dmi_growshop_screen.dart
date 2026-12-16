import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/growshop_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Growshop (`S01_growshop`) running on `growshop_catalog.json` +
/// `growshop_equipment_mapping.json` (`D-061`, `D-063`, `D-064`, `D-066`).
class DmiGrowshopScreen extends ConsumerStatefulWidget {
  /// Creates the DMI Growshop screen.
  const new({
    required this.onBack,
    this.onOpenSeedshop,
    this.animateScene = true,
    super.key,
  });

  /// Returns to the dashboard.
  final VoidCallback onBack;

  /// Optional shortcut into `S02_seedshop`.
  final VoidCallback? onOpenSeedshop;

  /// Enables periodic sprite animation inside the `S01_growshop` visual stage.
  final bool animateScene;

  @override
  ConsumerState<DmiGrowshopScreen> createState() => _DmiGrowshopScreenState();
}

class _DmiGrowshopScreenState extends ConsumerState<DmiGrowshopScreen>
    with SingleTickerProviderStateMixin {
  late final Future<_DmiShopData> _dataFuture = _loadData();
  late final TabController _tabs = TabController(length: 2, vsync: this);
  String? _selectedCategory;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<_DmiShopData> _loadData() async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString('assets/data/growshop_catalog.json'),
    ) as Map<String, Object?>;
    final mappingJson = jsonDecode(
      await rootBundle.loadString(
        'assets/data/growshop_equipment_mapping.json',
      ),
    ) as Map<String, Object?>;
    final starterJson = jsonDecode(
      await rootBundle.loadString('assets/data/starter_setup.json'),
    ) as Map<String, Object?>;
    final registry = await AssetRegistry.loadFromBundle();
    final catalog = ProductCatalog.fromJson(catalogJson);
    final mapping = GrowshopEquipmentMapping.fromJson(mappingJson);
    final starter = StarterSetupConfig.fromJson(starterJson);
    return _DmiShopData(
      service: GrowshopService(catalog: catalog, mapping: mapping),
      starterIds: starter.items.map((item) => item.productId).toSet(),
      registry: registry,
    );
  }

  void _purchase(
    BuildContext context,
    GrowshopService service,
    GameState game,
    ProductCatalogProduct product,
  ) {
    final result = service.purchase(
      state: game,
      productId: product.id,
      occurredAtUtc: ref.read(clockProvider).nowUtc(),
    );
    if (!result.succeeded) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureLabel(context, result.failure))),
      );
      return;
    }
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          _t(context, 'Gekauft: ${product.name}', 'Purchased: ${product.name}'),
        ),
      ),
    );
  }

  void _equip(
    BuildContext context,
    GrowshopService service,
    GameState game,
    String productId,
  ) {
    final result = service.equipItem(state: game, productId: productId);
    if (!result.succeeded) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureLabel(context, result.failure))),
      );
      return;
    }
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          _t(context, 'Ausrüstung platziert.', 'Equipment installed.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('dmi-shop-back'),
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(_t(context, 'Growshop (S01)', 'Grow shop (S01)')),
        actions: [
          if (widget.onOpenSeedshop != null)
            TextButton.icon(
              key: const Key('dmi-shop-open-seedshop'),
              onPressed: widget.onOpenSeedshop,
              icon: const Icon(Icons.spa_outlined),
              label: Text(_t(context, 'Seedshop', 'Seed shop')),
            ),
          if (game != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.toll_outlined, size: 18),
                  label: Text(l10n.academy_shell_coins(game.wallet.coins)),
                ),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(
              key: const Key('dmi-shop-catalog-tab'),
              icon: const Icon(Icons.storefront_outlined),
              text: _t(context, 'Sortiment', 'Catalogue'),
            ),
            Tab(
              key: const Key('dmi-shop-inventory-tab'),
              icon: const Icon(Icons.inventory_2_outlined),
              text: _t(context, 'Inventar', 'Inventory'),
            ),
          ],
        ),
      ),
      body: game == null
          ? Center(
              child: Text(
                _t(context, 'Spielstand wird geladen.', 'Loading savegame.'),
              ),
            )
          : FutureBuilder<_DmiShopData>(
              future: _dataFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    // l10n-ignore: diagnostic asset load error
                    child: Text('${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data!;
                return TabBarView(
                  controller: _tabs,
                  children: [
                    _buildCatalogTab(context, data, game),
                    _buildInventoryTab(context, data.service, game),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildCatalogTab(
    BuildContext context,
    _DmiShopData data,
    GameState game,
  ) {
    final products = data.service.mvpProducts;
    final categories = {
      for (final p in products)
        if (p.category != null) p.category!,
    }.toList()..sort();
    final filtered = _selectedCategory == null
        ? products
        : products.where((p) => p.category == _selectedCategory).toList();

    final hourOfDay = ref.read(clockProvider).nowUtc().toLocal().hour;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: Center(
              child: GrowshopSceneStage(
                registry: data.registry,
                hourOfDay: hourOfDay,
                animate: widget.animateScene,
                catalogueLabel: _t(
                  context,
                  'Theke · Alle MVP-Artikel anzeigen',
                  'Counter · Show all MVP items',
                ),
                tentsLabel: _t(
                  context,
                  'Demo-Zelt · Zelte & Strukturen filtern',
                  'Demo tent · Filter tents & structures',
                ),
                seedshopLabel: _t(
                  context,
                  'Tür · Zum Seedshop (S02) wechseln',
                  'Door · Go to Seed shop (S02)',
                ),
                onTapCatalogue: () => setState(() => _selectedCategory = null),
                onTapTents: () =>
                    setState(() => _selectedCategory = 'tents_structures'),
                onTapSeedshop: widget.onOpenSeedshop,
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(
                  _t(
                    context,
                    'Alle MVP (${products.length})',
                    'All MVP (${products.length})',
                  ),
                ),
                selected: _selectedCategory == null,
                onSelected: (_) => setState(() => _selectedCategory = null),
              ),
              for (final cat in categories) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final product = filtered[index];
              final isStarter = data.starterIds.contains(product.id);
              final unlocked = AcademyProgressService.isProductUnlocked(
                product,
                game.academyProgress,
              );
              final canBuyFailure = data.service.canBuy(product.id, game);
              return Card(
                key: Key('dmi-growshop-item-${product.id}'),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    isStarter ? '${product.name} · Starter' : product.name,
                  ),
                  subtitle: Text(
                    unlocked
                        ? 'Tier ${product.tier} · ${product.category ?? ''}'
                        : _t(
                            context,
                            'Gesperrt · Freischaltung: ${product.unlockAnyOf.join(', ')}',
                            'Locked · Unlock: ${product.unlockAnyOf.join(', ')}',
                          ),
                  ),
                  trailing: FilledButton(
                    key: Key('dmi-growshop-buy-${product.id}'),
                    onPressed: canBuyFailure == null
                        ? () => _purchase(context, data.service, game, product)
                        : null,
                    child: Text(
                      AppLocalizations.of(context)!
                          .academy_shell_coins(product.priceCoins),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryTab(
    BuildContext context,
    GrowshopService service,
    GameState game,
  ) {
    final entries = parseInventory(game.inventory);
    if (entries.isEmpty) {
      return Center(
        child: Text(
          _t(context, 'Noch keine Artikel im Inventar.', 'Inventory is empty.'),
        ),
      );
    }
    final installedPots = game.room.equipment.items.values
        .where((item) => item.type == 'fabric_pot' || item.type == 'pot')
        .length;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final product = service.catalog.productById(entry.itemId);
        final mapping = service.mapping.entryFor(entry.itemId);
        final equipable = mapping?.isEquipable ?? false;
        final isPot = mapping?.equipmentSlots.contains('pot') ?? false;
        final canEquipMore =
            equipable &&
            (!isPot || installedPots < (mapping?.maxInstalled ?? 3));
        final subtitle = entry.remainingUnits != null
            ? _t(
                context,
                'Menge: ${entry.quantity} · Rest: ${entry.remainingUnits!.toStringAsFixed(1)}',
                'Qty: ${entry.quantity} · Remaining: ${entry.remainingUnits!.toStringAsFixed(1)}',
              )
            : _t(context, 'Menge: ${entry.quantity}', 'Qty: ${entry.quantity}');
        return Card(
          key: Key('dmi-inventory-${entry.itemId}'),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(product?.name ?? entry.itemId),
            subtitle: Text(
              isPot
                  ? '$subtitle · ${_t(context, 'Töpfe platziert: $installedPots/3', 'Pots installed: $installedPots/3')}'
                  : subtitle,
            ),
            trailing: equipable
                ? FilledButton.tonal(
                    key: Key('dmi-equip-${entry.itemId}'),
                    onPressed: canEquipMore
                        ? () => _equip(context, service, game, entry.itemId)
                        : null,
                    child: Text(_t(context, 'Platzieren', 'Install')),
                  )
                : null,
          ),
        );
      },
    );
  }

  String _failureLabel(BuildContext context, GrowshopFailure? failure) =>
      switch (failure) {
        GrowshopFailure.unlockRequired => _t(
          context,
          'Zuerst die zugehörige Kurs-Einheit abschließen.',
          'Complete the required academy unit first.',
        ),
        GrowshopFailure.insufficientCoins => _t(
          context,
          'Nicht genügend Coins vorhanden.',
          'Insufficient coins.',
        ),
        GrowshopFailure.slotLimitReached => _t(
          context,
          'Maximale Platzierungsanzahl (3 Töpfe) erreicht.',
          'Maximum installation limit (3 pots) reached.',
        ),
        _ => _t(context, 'Aktion nicht verfügbar.', 'Action unavailable.'),
      };
}

final class _DmiShopData {
  const _DmiShopData({
    required this.service,
    required this.starterIds,
    required this.registry,
  });

  final GrowshopService service;
  final Set<String> starterIds;
  final AssetRegistry registry;
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
