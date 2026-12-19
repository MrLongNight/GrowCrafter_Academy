import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/growshop_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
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
    this.initialTab = 0,
    this.onPlayAudio,
    this.onGameplayInteraction,
    this.terminalMode = false,
    super.key,
  });

  /// Returns to the dashboard.
  final VoidCallback onBack;

  /// Optional shortcut into `S02_seedshop`.
  final VoidCallback? onOpenSeedshop;

  /// Enables periodic sprite animation inside the `S01_growshop` visual stage.
  final bool animateScene;

  /// Initial tab index; the world HUD opens directly on inventory.
  final int initialTab;

  /// Optional audio cue hook triggered on purchase or equip actions.
  final ValueChanged<AudioCue>? onPlayAudio;

  /// Validates and forwards stable gameplay events to the host integration.
  /// A false result leaves the precomputed transaction unapplied.
  final bool Function(GameplayInteraction interaction)? onGameplayInteraction;

  /// Opens the equipment catalogue as the full-screen ordering-terminal display.
  final bool terminalMode;

  @override
  ConsumerState<DmiGrowshopScreen> createState() => _DmiGrowshopScreenState();
}

class _DmiGrowshopScreenState extends ConsumerState<DmiGrowshopScreen>
    with SingleTickerProviderStateMixin {
  late final Future<_DmiShopData> _dataFuture = _loadData();
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 1).toInt(),
  );
  String? _selectedCategory;
  final DraggableScrollableController _catalogSheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    _tabs.dispose();
    _catalogSheetController.dispose();
    super.dispose();
  }

  Future<_DmiShopData> _loadData() async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/growshop_catalog.json',
      ),
    ) as Map<String, Object?>;
    final mappingJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/growshop_equipment_mapping.json',
      ),
    ) as Map<String, Object?>;
    final starterJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/starter_setup.json',
      ),
    ) as Map<String, Object?>;
    final seedCatalogJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/seedshop_catalog.json',
      ),
    ) as Map<String, Object?>;
    final registry = await AssetRegistry.loadFromBundle();
    final catalog = ProductCatalog.fromJson(catalogJson);
    final seedCatalog = ProductCatalog.fromJson(seedCatalogJson);
    final mapping = GrowshopEquipmentMapping.fromJson(mappingJson);
    final starter = StarterSetupConfig.fromJson(starterJson);
    return _DmiShopData(
      service: GrowshopService(catalog: catalog, mapping: mapping),
      seedCatalog: seedCatalog,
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
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureLabel(context, result.failure))),
      );
      return;
    }
    final accepted = widget.onGameplayInteraction?.call(
      GameplayInteraction(
        actionId: 'shop.purchase',
        targetId: product.id,
        sceneId: 'S01_growshop',
        requirementIds: product.unlockAnyOf,
        resultId: 'inventory.item_added',
        saveMutationId: 'wallet.debit_inventory.add',
        audioEventId: 'ui.confirm',
        characterAnimationActionId: 'inspect',
      ),
    );
    if (accepted == false) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.dmi_growshop_action_unavailable,
          ),
        ),
      );
      return;
    }
    widget.onPlayAudio?.call(AudioCue.uiConfirm);
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.dmi_growshop_purchased(product.name),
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
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureLabel(context, result.failure))),
      );
      return;
    }
    final accepted = widget.onGameplayInteraction?.call(
      GameplayInteraction(
        actionId: 'shop.equip',
        targetId: productId,
        sceneId: 'S01_growshop',
        resultId: 'equipment.installed',
        saveMutationId: 'equipment.install',
        audioEventId: 'ui.confirm',
        characterAnimationActionId: 'use_tool',
      ),
    );
    if (accepted == false) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.dmi_growshop_action_unavailable,
          ),
        ),
      );
      return;
    }
    widget.onPlayAudio?.call(AudioCue.uiConfirm);
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.dmi_growshop_equipment_installed,
        ),
      ),
    );
  }

  void _unequip(
    BuildContext context,
    GrowshopService service,
    GameState game,
    String productId,
  ) {
    final result = service.unequipItem(state: game, productId: productId);
    if (!result.succeeded) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureLabel(context, result.failure))),
      );
      return;
    }
    final accepted = widget.onGameplayInteraction?.call(
      GameplayInteraction(
        actionId: 'shop.unequip',
        targetId: productId,
        sceneId: 'S01_growshop',
        resultId: 'equipment.removed',
        saveMutationId: 'equipment.remove',
        audioEventId: 'ui.confirm',
        characterAnimationActionId: 'use_tool',
      ),
    );
    if (accepted == false) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.dmi_growshop_action_unavailable,
          ),
        ),
      );
      return;
    }
    widget.onPlayAudio?.call(AudioCue.uiConfirm);
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.dmi_growshop_equipment_removed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    return Scaffold(
      appBar: widget.terminalMode ? null : AppBar(
        leading: IconButton(
          key: const Key('dmi-shop-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(AppLocalizations.of(context)!.dmi_growshop_grow_shop_s01),
        actions: [
          if (widget.onOpenSeedshop != null)
            TextButton.icon(
              key: const Key('dmi-shop-open-seedshop'),
              onPressed: widget.onOpenSeedshop,
              icon: const Icon(Icons.spa_outlined),
              label: Text(AppLocalizations.of(context)!.dmi_growshop_seed_shop),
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
              text: AppLocalizations.of(context)!.dmi_growshop_catalogue,
            ),
            Tab(
              key: const Key('dmi-shop-inventory-tab'),
              icon: const Icon(Icons.inventory_2_outlined),
              text: AppLocalizations.of(context)!.dmi_growshop_inventory,
            ),
          ],
        ),
      ),
      body: game == null
          ? Center(
              child: Text(
                AppLocalizations.of(context)!.dmi_growshop_loading_savegame,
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
                if (widget.terminalMode) {
                  return _buildTerminalDisplay(context, data, game);
                }
                return TabBarView(
                  controller: _tabs,
                  children: [
                    _buildCatalogTab(context, data, game),
                    _buildInventoryTab(context, data, game),
                  ],
                );
              },
            ),
    );
  }

  void _openOrderingTerminal() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (routeContext) => DmiGrowshopScreen(
          terminalMode: true,
          onBack: () => Navigator.of(routeContext).pop(),
          onPlayAudio: widget.onPlayAudio,
          onGameplayInteraction: widget.onGameplayInteraction,
        ),
      ),
    );
  }

  Widget _buildTerminalDisplay(
    BuildContext context,
    _DmiShopData data,
    GameState game,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final products = data.service.mvpProducts;
    final categories = {
      for (final product in products)
        if (product.category != null) product.category!,
    }.toList()..sort();
    final filtered = _selectedCategory == null
        ? products
        : products.where((product) => product.category == _selectedCategory).toList();

    return ColoredBox(
      color: const Color(0xFF07120E),
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'game_assets/runtime/scenes/S01_growshop/l3_occlusion/terminal_display_bezel_trans_OK.webp',
                    fit: BoxFit.fill,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFF17251F),
                    ),
                  ),
                  Positioned(
                    left: width * 0.085,
                    top: height * 0.115,
                    width: width * 0.83,
                    height: height * 0.765,
                    child: Material(
                      color: const Color(0xFF10251C),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'GROW EQUIPMENT',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: Color(0xFFE6F2E9),
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                                Text(
                                  l10n.academy_shell_coins(game.wallet.coins),
                                  style: const TextStyle(
                                    color: Color(0xFFE6F2E9),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 34,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  ChoiceChip(
                                    label: Text(l10n.dmi_growshop_all_mvp(products.length)),
                                    selected: _selectedCategory == null,
                                    onSelected: (_) => setState(() => _selectedCategory = null),
                                  ),
                                  for (final category in categories)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: ChoiceChip(
                                        label: Text(category),
                                        selected: _selectedCategory == category,
                                        onSelected: (_) => setState(() => _selectedCategory = category),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final product = filtered[index];
                                  final failure = data.service.canBuy(product.id, game);
                                  final unlocked = AcademyProgressService.isProductUnlocked(
                                    product,
                                    game.academyProgress,
                                  );
                                  return Card(
                                    color: const Color(0xFF1B3A2D),
                                    margin: const EdgeInsets.only(bottom: 3),
                                    child: ListTile(
                                      dense: true,
                                      visualDensity: VisualDensity.compact,
                                      title: Text(
                                        product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                      subtitle: Text(
                                        unlocked
                                            ? 'Tier ${product.tier} · ${product.category ?? ''}'
                                            : l10n.dmi_growshop_locked_unlock(product.unlockAnyOf.join(', ')),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Color(0xFFB8D0BF)),
                                      ),
                                      trailing: SizedBox(
                                        width: 82,
                                        child: FilledButton.tonal(
                                          onPressed: failure == null
                                              ? () => _purchase(context, data.service, game, product)
                                              : null,
                                          child: Text(l10n.academy_shell_coins(product.priceCoins)),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: height * 0.015,
                    right: width * 0.035,
                    child: IconButton(
                      key: const Key('dmi-terminal-close'),
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _expandCatalog() {
    if (_catalogSheetController.isAttached) {
      _catalogSheetController.animateTo(
        0.82,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _showProductDetails(
    BuildContext context,
    _DmiShopData data,
    GameState game,
    ProductCatalogProduct product,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final brand = data.service.catalog.brands
        .where((entry) => entry['brand_id'] == product.brandId)
        .firstOrNull;
    final failure = data.service.canBuy(product.id, game);
    final summary = product.rawData['tradeoff_summary'];
    final stats = product.simStats;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(product.name),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Produkt-ID: ${product.id}'),
                Text('Kategorie: ${product.category ?? '-'}'),
                if (product.subcategory != null)
                  Text('Unterkategorie: ${product.subcategory}'),
                Text('Tier: ${product.tier}'),
                if (brand?['name'] is String) Text('Marke: ${brand!['name']}'),
                const SizedBox(height: 8),
                Text(l10n.academy_shell_coins(product.priceCoins)),
                if (summary is String) ...[
                  const SizedBox(height: 8),
                  Text(summary),
                ],
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final entry in stats.entries)
                    Text('${entry.key}: ${entry.value}'),
                ],
                if (failure != null) ...[
                  const SizedBox(height: 8),
                  Text(_failureLabel(context, failure)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              MaterialLocalizations.of(dialogContext).closeButtonLabel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogTab(
    BuildContext context,
    _DmiShopData data,
    GameState game,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final products = data.service.mvpProducts;
    final categories = {
      for (final p in products)
        if (p.category != null) p.category!,
    }.toList()..sort();
    final filtered = _selectedCategory == null
        ? products
        : products.where((p) => p.category == _selectedCategory).toList();
    final hourOfDay = ref.read(clockProvider).nowUtc().toLocal().hour;
    final catalogueLabel = l10n.dmi_growshop_counter_show_all_mvp_items;
    final tentsLabel = l10n.dmi_growshop_demo_tent_filter_tents_structures;
    final seedshopLabel = l10n.dmi_growshop_door_go_to_seed_shop;
    final stage = GrowshopSceneStage(
      registry: data.registry,
      hourOfDay: hourOfDay,
      animate: widget.animateScene,
      catalogueLabel: catalogueLabel,
      tentsLabel: tentsLabel,
      seedshopLabel: seedshopLabel,
    );
    final hotspots = <WalkerHotspot>[
      WalkerHotspot(
        id: 'growshop-counter',
        bounds: const Rect.fromLTWH(0.30, 0.36, 0.24, 0.46),
        destination: const Offset(0.42, 0.88),
        label: catalogueLabel,
        interaction: GameplayInteraction(
          actionId: 'shop.open_catalog',
          targetId: 'growshop-counter',
          sceneId: 'S01_growshop',
          resultId: 'catalog.open',
          characterAnimationActionId: 'inspect',
        ),
        onArrive: () {
          setState(() => _selectedCategory = null);
          _expandCatalog();
        },
      ),
      WalkerHotspot(
        id: 'growshop-demo-tent',
        bounds: const Rect.fromLTWH(0.012, 0.475, 0.165, 0.375),
        destination: const Offset(0.18, 0.88),
        label: tentsLabel,
        interaction: GameplayInteraction(
          actionId: 'shop.filter_tents',
          targetId: 'growshop-demo-tent',
          sceneId: 'S01_growshop',
          resultId: 'catalog.filtered',
          characterAnimationActionId: 'inspect',
        ),
        onArrive: () {
          setState(() => _selectedCategory = 'tents_structures');
          _expandCatalog();
        },
      ),
      WalkerHotspot(
        id: 'growshop-ordering-terminal',
        bounds: const Rect.fromLTWH(0.025, 0.18, 0.15, 0.28),
        destination: const Offset(0.12, 0.87),
        label: 'Growshop ordering terminal',
        interaction: GameplayInteraction(
          actionId: 'shop.open_terminal',
          targetId: 'growshop-ordering-terminal',
          sceneId: 'S01_growshop',
          resultId: 'terminal.open',
          characterAnimationActionId: 'inspect',
        ),
        onArrive: _openOrderingTerminal,
      ),
      if (widget.onOpenSeedshop != null)
        WalkerHotspot(
          id: 'growshop-seedshop-door',
          bounds: const Rect.fromLTWH(0.76, 0.18, 0.20, 0.68),
          destination: const Offset(0.84, 0.88),
          label: seedshopLabel,
          interaction: GameplayInteraction(
            actionId: 'world.open_seedshop',
            targetId: 'growshop-seedshop-door',
            sceneId: 'S01_growshop',
            resultId: 'scene.open_seedshop',
          ),
          onArrive: widget.onOpenSeedshop!,
        ),
    ];

    Widget buildProductCard(BuildContext context, int index) {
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
          onTap: () => _showProductDetails(context, data, game, product),
          title: Text(isStarter ? '${product.name} · Starter' : product.name),
          subtitle: Text(
            unlocked
                ? 'Tier ${product.tier} · ${product.category ?? ''}'
                : l10n.dmi_growshop_locked_unlock(
                    product.unlockAnyOf.join(', '),
                  ),
          ),
          trailing: FilledButton(
            key: Key('dmi-growshop-buy-${product.id}'),
            onPressed: canBuyFailure == null
                ? () => _purchase(context, data.service, game, product)
                : null,
            child: Text(l10n.academy_shell_coins(product.priceCoins)),
          ),
        ),
      );
    }

    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.dmi_growshop_all_mvp(products.length)),
            selected: _selectedCategory == null,
            onSelected: (_) => setState(() => _selectedCategory = null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(category),
              selected: _selectedCategory == category,
              onSelected: (_) => setState(() => _selectedCategory = category),
            ),
          ],
        ],
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: WalkerCharacter(
              key: const Key('dmi-growshop-walker'),
              characterLabel: l10n.menu_subtitle,
              child: stage,
              // Keep the player on the foreground floor, in front of counter occlusion.
              walkablePolygon: const [
                Offset(0.03, 0.78),
                Offset(0.97, 0.78),
                Offset(1, 0.98),
                Offset(0, 0.98),
              ],
              foreground: GrowshopSceneForeground(
                registry: data.registry,
                hourOfDay: hourOfDay,
                animate: widget.animateScene,
              ),
              onInteraction: (interaction) =>
                  widget.onGameplayInteraction?.call(interaction) ?? true,
              hotspots: hotspots,
            ),
          ),
        ),
        DraggableScrollableSheet(
          controller: _catalogSheetController,
          initialChildSize: 0.38,
          minChildSize: 0.22,
          maxChildSize: 0.84,
          builder: (context, scrollController) => Material(
            elevation: 10,
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  chips,
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                      itemCount: filtered.length,
                      itemBuilder: buildProductCard,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryTab(
    BuildContext context,
    _DmiShopData data,
    GameState game,
  ) {
    final service = data.service;
    final entries = parseInventory(game.inventory);
    if (entries.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.dmi_growshop_inventory_is_empty,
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
        final seedProduct = data.seedCatalog.productById(entry.itemId);
        final mapping = service.mapping.entryFor(entry.itemId);
        final equipable = mapping?.isEquipable ?? false;
        final isPot = mapping?.equipmentSlots.contains('pot') ?? false;
        final isInstalled =
            game.room.equipment.items.values.any(
              (item) => item.attributes['sourceProductId'] == entry.itemId,
            ) ||
            ((mapping?.equipmentSlots.contains('tent') ?? false) &&
                game.room.tent == entry.itemId);
        final canEquipMore =
            equipable &&
            (!isPot || installedPots < (mapping?.maxInstalled ?? 3)) &&
            (!isInstalled || isPot);
        final subtitle = entry.remainingUnits != null
            ? AppLocalizations.of(context)!.dmi_growshop_qty_remaining(
                entry.quantity,
                entry.remainingUnits!.toStringAsFixed(1),
              )
            : AppLocalizations.of(context)!.dmi_growshop_qty(entry.quantity);
        return Card(
          key: Key('dmi-inventory-${entry.itemId}'),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(product?.name ?? seedProduct?.name ?? entry.itemId),
            subtitle: Text(
              isPot
                  ? '$subtitle · ${AppLocalizations.of(context)!.dmi_growshop_pots_installed_3(installedPots)}'
                  : subtitle,
            ),
            trailing: !equipable
                ? null
                : isPot
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FilledButton.tonal(
                        key: Key('dmi-equip-${entry.itemId}'),
                        onPressed: canEquipMore
                            ? () => _equip(context, service, game, entry.itemId)
                            : null,
                        child: Text(
                          AppLocalizations.of(context)!.dmi_growshop_install,
                        ),
                      ),
                      if (isInstalled)
                        TextButton(
                          key: Key('dmi-unequip-${entry.itemId}'),
                          onPressed: () =>
                              _unequip(context, service, game, entry.itemId),
                          child: Text(
                            AppLocalizations.of(context)!
                                .dmi_growshop_remove_equipment,
                          ),
                        ),
                    ],
                  )
                : FilledButton.tonal(
                    key: Key(
                      (isInstalled ? 'dmi-unequip-' : 'dmi-equip-') +
                          entry.itemId,
                    ),
                    onPressed: isInstalled
                        ? () => _unequip(context, service, game, entry.itemId)
                        : canEquipMore
                        ? () => _equip(context, service, game, entry.itemId)
                        : null,
                    child: Text(
                      isInstalled
                          ? AppLocalizations.of(context)!
                                .dmi_growshop_remove_equipment
                          : AppLocalizations.of(context)!.dmi_growshop_install,
                    ),
                  ),
          ),
        );
      },
    );
  }

  String _failureLabel(BuildContext context, GrowshopFailure? failure) =>
      switch (failure) {
        GrowshopFailure.unlockRequired => AppLocalizations.of(
          context,
        )!.dmi_growshop_complete_the_required_academy_unit,
        GrowshopFailure.insufficientCoins => AppLocalizations.of(
          context,
        )!.dmi_growshop_insufficient_coins,
        GrowshopFailure.slotLimitReached => AppLocalizations.of(
          context,
        )!.dmi_growshop_maximum_installation_limit_3_pots,
        _ => AppLocalizations.of(context)!.dmi_growshop_action_unavailable,
      };
}

final class _DmiShopData {
  const _DmiShopData({
    required this.service,
    required this.seedCatalog,
    required this.starterIds,
    required this.registry,
  });

  final GrowshopService service;
  final ProductCatalog seedCatalog;
  final Set<String> starterIds;
  final AssetRegistry registry;
}
