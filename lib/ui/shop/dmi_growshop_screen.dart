import 'dart:convert';
import 'dart:math' as math;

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
import 'package:growcrafter_academy/game/collapsible_game_hud_bar.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/equipment_frames_catalog.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart'
    as scene_layout;
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Growshop (`S01_growshop`) running on `growshop_catalog.json` +
/// `growshop_equipment_mapping.json` (`D-061`, `D-063`, `D-064`, `D-066`).
class DmiGrowshopScreen extends ConsumerStatefulWidget {
  /// Creates the DMI Growshop screen.
  const new({
    required this.onBack,
    this.onOpenSeedshop,
    this.onOpenMap,
    this.onOpenGrowLink,
    this.onOpenSettings,
    this.animateScene = true,
    this.initialTab = 0,
    this.onPlayAudio,
    this.onGameplayInteraction,
    this.terminalMode = false,
    this.initialCategory,
    this.discoMode = false,
    this.variationSeed,
    super.key,
  });

  /// Returns to the dashboard.
  final VoidCallback onBack;

  /// Optional shortcut into `S02_seedshop`.
  final VoidCallback? onOpenSeedshop;

  /// Optional map shortcut in the floating scene HUD.
  final VoidCallback? onOpenMap;

  /// Optional GrowLink shortcut in the floating scene HUD.
  final VoidCallback? onOpenGrowLink;

  /// Optional settings shortcut in the floating scene HUD.
  final VoidCallback? onOpenSettings;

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

  /// Optional category selected when the ordering terminal opens.
  final String? initialCategory;

  /// Enables the Growshop's disco lighting presentation.
  final bool discoMode;

  /// Optional deterministic seed for scene prop and sky variation (tests).
  final int? variationSeed;

  @override
  ConsumerState<DmiGrowshopScreen> createState() => _DmiGrowshopScreenState();
}

class _DmiGrowshopScreenState extends ConsumerState<DmiGrowshopScreen>
    with SingleTickerProviderStateMixin {
  late final Future<_DmiShopData> _dataFuture = _loadData();
  late final int _variationSeed;
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 1),
  );
  String? _selectedCategory;
  bool _doorOpen = false;
  final SceneInspectorController _inspectorController =
      SceneInspectorController(sceneId: 'S01_growshop');

  @override
  void initState() {
    super.initState();
    _variationSeed = widget.variationSeed ?? math.Random().nextInt(0x7fffffff);
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _inspectorController.dispose();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _openSeedshopDoor() async {
    setState(() => _doorOpen = true);
    if (widget.animateScene) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;
    widget.onOpenSeedshop?.call();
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
    final equipmentFrames = await EquipmentFramesCatalog.loadFromBundle();
    final layoutConfig = await scene_layout.SceneLayoutConfig.loadFromBundle(
      scene_layout.SceneLayoutConfig.assetPath,
    );
    final catalog = ProductCatalog.fromJson(catalogJson);
    final seedCatalog = ProductCatalog.fromJson(seedCatalogJson);
    final mapping = GrowshopEquipmentMapping.fromJson(mappingJson);
    final starter = StarterSetupConfig.fromJson(starterJson);
    return _DmiShopData(
      service: GrowshopService(catalog: catalog, mapping: mapping),
      seedCatalog: seedCatalog,
      starterIds: starter.items.map((item) => item.productId).toSet(),
      registry: registry,
      equipmentFrames: equipmentFrames,
      layoutConfig: layoutConfig,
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
    final game = ref.watch(gameSessionProvider);
    return Scaffold(
      body: SafeArea(
        child: game == null
            ? const Center(child: CircularProgressIndicator())
            : FutureBuilder<_DmiShopData>(
                future: _dataFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      // l10n-ignore: diagnostic asset load error.
                      child: Text('${snapshot.error}'),
                    );
                  }
                  if (!snapshot.hasData) {
                    if (widget.terminalMode) {
                      return _buildTerminalLoadingDisplay(context);
                    }
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data!;
                  _inspectorController.attachLayout(data.layoutConfig);
                  if (widget.terminalMode) {
                    return _buildTerminalDisplay(context, data, game);
                  }
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: KeyedSubtree(
                            key: ValueKey<int>(_tabs.index),
                            child: _tabs.index == 0
                                ? _buildCatalogTab(context, data)
                                : _buildInventoryTab(context, data, game),
                          ),
                        ),
                      ),
                      _buildShopHud(context, game),
                      if (_tabs.index == 0)
                        SceneInspectorDrawer(
                          controller: _inspectorController,
                          showNpcControls: true,
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  void _selectTab(int index) {
    if (_tabs.index == index) return;
    setState(() => _tabs.index = index);
  }

  Widget _buildShopHud(BuildContext context, GameState game) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hour = ref.read(clockProvider).nowUtc().toLocal().hour;
    final timeLabel = '${hour.toString().padLeft(2, '0')}:00';
    return Center(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 8,
              left: 8,
              child: CollapsibleGameHudBar(
                isTop: true,
                collapsedChild: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: const Key('dmi-shop-back'),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back, size: 16),
                    ),
                    Icon(Icons.spa_outlined, size: 16, color: scheme.primary),
                  ],
                ),
                expandedChild: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: const Key('dmi-shop-back'),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back, size: 16),
                    ),
                    if (widget.onOpenMap != null)
                      IconButton(
                        key: const Key('dmi-shop-map'),
                        tooltip: l10n.world_hud_map,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 28,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: widget.onOpenMap,
                        icon: const Icon(Icons.map_outlined, size: 16),
                      ),
                    const SizedBox(width: 4),
                    // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                    Text(
                      'Growshop',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    _hudDivider(),
                    Icon(Icons.toll_outlined, size: 15, color: scheme.primary),
                    const SizedBox(width: 3),
                    Text(
                      l10n.academy_shell_coins(game.wallet.coins),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    _hudDivider(),
                    Icon(Icons.schedule, size: 15, color: scheme.primary),
                    const SizedBox(width: 3),
                    Text(
                      timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: CollapsibleGameHudBar(
                isTop: false,
                collapsedChild: const SizedBox.shrink(),
                expandedChild: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.onOpenGrowLink != null)
                      _shopHudAction(
                        context,
                        keyName: 'dmi-shop-phone',
                        label: 'GrowLink',
                        icon: Icons.phone_iphone_outlined,
                        onPressed: widget.onOpenGrowLink!,
                      ),
                    if (widget.onOpenSettings != null)
                      _shopHudAction(
                        context,
                        keyName: 'dmi-shop-settings',
                        label: l10n.world_hud_settings,
                        icon: Icons.settings_outlined,
                        onPressed: widget.onOpenSettings!,
                      ),
                    _shopHudAction(
                      context,
                      keyName: 'dmi-shop-inventory-tab',
                      label: l10n.dmi_growshop_inventory,
                      icon: Icons.backpack_outlined,
                      onPressed: () => _selectTab(_tabs.index == 1 ? 0 : 1),
                      selected: _tabs.index == 1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hudDivider() => Container(
    width: 1,
    height: 18,
    margin: const EdgeInsets.symmetric(horizontal: 7),
    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20),
  );

  Widget _shopHudAction(
    BuildContext context, {
    required String keyName,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool selected = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.18)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key(keyName),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: scheme.onSurface),
                const SizedBox(width: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openOrderingTerminal({String? category}) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (routeContext, animation, secondaryAnimation) =>
            DmiGrowshopScreen(
              terminalMode: true,
              initialCategory: category,
              onBack: () => Navigator.of(routeContext).pop(),
              onPlayAudio: widget.onPlayAudio,
              onGameplayInteraction: widget.onGameplayInteraction,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              alignment: const Alignment(-0.2, 0.4),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildTerminalLoadingDisplay(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF07120E),
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xFF10251C)),
              Image.asset(
                'game_assets/runtime/scenes/S01_growshop/l3_occlusion/terminal_display_bezel_trans.webp',
                fit: BoxFit.fill,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: Color(0xFF17251F)),
              ),
              const FractionallySizedBox(
                widthFactor: 0.83,
                heightFactor: 0.765,
                child: ColoredBox(color: Color(0xFF10251C)),
              ),
              Positioned(
                top: 0.015,
                right: 0.035,
                child: IconButton(
                  key: const Key('dmi-terminal-close'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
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
        : products
              .where((product) => product.category == _selectedCategory)
              .toList();
    final bezel = data.registry.findSceneFile(
      'S01_growshop',
      'terminal_display_bezel_trans.webp',
    );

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
                  if (bezel == null) const ColoredBox(color: Color(0xFF17251F)),
                  if (bezel != null)
                    Image.asset(
                      bezel.file,
                      fit: BoxFit.fill,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: Color(0xFF17251F)),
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
                                  child:
                                      // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                                      Text(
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
                                    label: Text(
                                      l10n.dmi_growshop_all_mvp(
                                        products.length,
                                      ),
                                    ),
                                    selected: _selectedCategory == null,
                                    onSelected: (_) => setState(
                                      () => _selectedCategory = null,
                                    ),
                                  ),
                                  for (final category in categories)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: ChoiceChip(
                                        label: Text(category),
                                        selected: _selectedCategory == category,
                                        onSelected: (_) => setState(
                                          () => _selectedCategory = category,
                                        ),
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
                                  final failure = data.service.canBuy(
                                    product.id,
                                    game,
                                  );
                                  final unlocked =
                                      AcademyProgressService.isProductUnlocked(
                                        product,
                                        game.academyProgress,
                                      );
                                  final equipmentFrame = data.equipmentFrames
                                      .frameFor(
                                        product.id,
                                        EquipmentFrameVariant.shopCard,
                                      );
                                  return Card(
                                    key: Key('dmi-growshop-item-${product.id}'),
                                    color: const Color(0xFF1B3A2D),
                                    margin: const EdgeInsets.only(bottom: 3),
                                    child: ListTile(
                                      onTap: () => _showProductDetails(
                                        context,
                                        data,
                                        game,
                                        product,
                                      ),
                                      dense: true,
                                      visualDensity: VisualDensity.compact,
                                      leading: SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: equipmentFrame == null
                                            ? Icon(
                                                Icons.inventory_2_outlined,
                                                key: ValueKey<String>(
                                                  'shop-fallback-${product.id}',
                                                ),
                                                color: const Color(0xFFB8D0BF),
                                              )
                                            : Image.asset(
                                                equipmentFrame.assetPath,
                                                key: ValueKey<String>(
                                                  'shop-frame-${product.id}',
                                                ),
                                                fit: BoxFit.contain,
                                                errorBuilder: (_, _, _) =>
                                                    const Icon(
                                                      Icons
                                                          .inventory_2_outlined,
                                                      color: Color(0xFFB8D0BF),
                                                    ),
                                              ),
                                      ),
                                      title: Text(
                                        product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      subtitle: Text(
                                        unlocked
                                            ? 'Tier ${product.tier} · ${product.category ?? ''}'
                                            : l10n.dmi_growshop_locked_unlock(
                                                product.unlockAnyOf.join(', '),
                                              ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFFB8D0BF),
                                        ),
                                      ),
                                      trailing: SizedBox(
                                        width: 82,
                                        child: FilledButton.tonal(
                                          key: Key(
                                            'dmi-growshop-buy-${product.id}',
                                          ),
                                          onPressed: failure == null
                                              ? () => _purchase(
                                                  context,
                                                  data.service,
                                                  game,
                                                  product,
                                                )
                                              : null,
                                          child: Text(
                                            l10n.academy_shell_coins(
                                              product.priceCoins,
                                            ),
                                          ),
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
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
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
                // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                Text('Produkt-ID: ${product.id}'),
                // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                Text('Kategorie: ${product.category ?? '-'}'),
                if (product.subcategory != null)
                  // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                  Text('Unterkategorie: ${product.subcategory}'),
                // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                Text('Tier: ${product.tier}'),
                if (brand?['name'] is String)
                  // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                  Text('Marke: ${brand!['name']}'),
                const SizedBox(height: 8),
                Text(l10n.academy_shell_coins(product.priceCoins)),
                if (summary is String) ...[
                  const SizedBox(height: 8),
                  Text(summary),
                ],
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final entry in stats.entries)
                    // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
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

  Widget _buildCatalogTab(BuildContext context, _DmiShopData data) {
    final l10n = AppLocalizations.of(context)!;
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
      layoutConfig: data.layoutConfig,
      variationSeed: _variationSeed,
      discoMode: widget.discoMode,
      inspector: _inspectorController,
    );
    final hotspots = <WalkerHotspot>[
      WalkerHotspot(
        id: 'growshop-demo-tent',
        bounds: const Rect.fromLTWH(0.012, 0.475, 0.165, 0.375),
        destination: const Offset(0.12, 0.87),
        label: tentsLabel,
        interaction: const GameplayInteraction(
          actionId: 'shop.open_terminal',
          targetId: 'growshop-demo-tent',
          sceneId: 'S01_growshop',
          resultId: 'terminal.open',
          characterAnimationActionId: 'inspect',
        ),
        onArrive: () => _openOrderingTerminal(category: 'tents_structures'),
      ),
      WalkerHotspot(
        id: 's01-hotspot-terminal',
        bounds: const Rect.fromLTWH(0.45, 0.55, 0.07, 0.14),
        destination: const Offset(0.48, 0.86),
        label: 'Growshop Bestellterminal',
        interaction: const GameplayInteraction(
          actionId: 'shop.open_terminal',
          targetId: 's01-hotspot-terminal',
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
          interaction: const GameplayInteraction(
            actionId: 'world.open_seedshop',
            targetId: 'growshop-seedshop-door',
            sceneId: 'S01_growshop',
            resultId: 'scene.open_seedshop',
          ),
          onArrive: _openSeedshopDoor,
        ),
    ];

    return Center(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: AnimatedBuilder(
          animation: _inspectorController,
          builder: (context, _) => WalkerCharacter(
            key: const Key('dmi-growshop-walker'),
            characterLabel: l10n.menu_subtitle,
            editorModeActive: _inspectorController.isOpen,
            initialPosition: const Offset(0.58, 0.89),
            walkablePolygon: const [
              Offset(0.03, 0.78),
              Offset(0.97, 0.78),
              Offset(1, 0.98),
              Offset(0, 0.98),
            ],
            foregroundBuilder: (playerY) => GrowshopSceneForeground(
              registry: data.registry,
              hourOfDay: hourOfDay,
              animate: widget.animateScene,
              layoutConfig: data.layoutConfig,
              variationSeed: _variationSeed,
              discoMode: widget.discoMode,
              doorOpen: _doorOpen,
              playerY: playerY,
            ),
            onInteraction: (interaction) =>
                widget.onGameplayInteraction?.call(interaction) ?? true,
            hotspots: hotspots,
            child: stage,
          ),
        ),
      ),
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
        final potActions = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(product?.name ?? seedProduct?.name ?? entry.itemId),
              subtitle:
                  // l10n-ignore: Shop catalog/terminal display label pending ARB extraction
                  Text(
                    '$subtitle · ${AppLocalizations.of(context)!.dmi_growshop_pots_installed_3(installedPots)}',
                  ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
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
                  FilledButton.tonal(
                    key: Key('dmi-equip-${entry.itemId}'),
                    onPressed: canEquipMore
                        ? () => _equip(context, service, game, entry.itemId)
                        : null,
                    child: Text(
                      AppLocalizations.of(context)!.dmi_growshop_install,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        return Card(
          key: Key('dmi-inventory-${entry.itemId}'),
          margin: const EdgeInsets.only(bottom: 8),
          child: equipable && isPot
              ? potActions
              : ListTile(
                  title: Text(
                    product?.name ?? seedProduct?.name ?? entry.itemId,
                  ),
                  subtitle: Text(subtitle),
                  trailing: !equipable
                      ? null
                      : FilledButton.tonal(
                          key: Key(
                            (isInstalled ? 'dmi-unequip-' : 'dmi-equip-') +
                                entry.itemId,
                          ),
                          onPressed: isInstalled
                              ? () => _unequip(
                                  context,
                                  service,
                                  game,
                                  entry.itemId,
                                )
                              : canEquipMore
                              ? () =>
                                    _equip(context, service, game, entry.itemId)
                              : null,
                          child: Text(
                            isInstalled
                                ? AppLocalizations.of(context)!
                                      .dmi_growshop_remove_equipment
                                : AppLocalizations.of(context)!
                                      .dmi_growshop_install,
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
    required this.equipmentFrames,
    required this.layoutConfig,
  });

  final GrowshopService service;
  final ProductCatalog seedCatalog;
  final Set<String> starterIds;
  final AssetRegistry registry;
  final EquipmentFramesCatalog equipmentFrames;

  final scene_layout.SceneLayoutConfig layoutConfig;
}
