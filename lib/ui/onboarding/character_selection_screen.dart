import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/onboarding/c01_rig_editor_panel.dart';
import 'package:material_ui/material_ui.dart';

/// First-run identity screen for the one playable MVP character.
///
/// The screen uses the GrowCrafter comic palette and presents C01 as a
/// full-body botanical character reveal.
class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({
    required this.initialAppearance,
    required this.onComplete,
    this.screenTitle,
    this.screenDescription,
    this.characterName,
    this.characterDescription,
    this.futureCharacterLabel,
    this.continueLabel,
    this.onOpenCharacterDesigner,
    this.debugGrid = false,
    super.key,
  });

  final Map<String, Object?> initialAppearance;
  final ValueChanged<Map<String, Object?>> onComplete;
  final String? screenTitle;
  final String? screenDescription;
  final String? characterName;
  final String? characterDescription;
  final String? futureCharacterLabel;
  final String? continueLabel;

  /// Opens the full wardrobe during first-run setup.
  final VoidCallback? onOpenCharacterDesigner;

  /// Shows the calibration grid only during deliberate layout debugging.
  final bool debugGrid;

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  bool _editorActive = false;
  bool _appearanceChanged = false;
  late CharacterAppearanceProfile _appearance;

  @override
  void initState() {
    super.initState();
    _appearance = _readAppearance();
  }

  @override
  void didUpdateWidget(CharacterSelectionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The full wardrobe saved a new look while this screen stayed mounted.
    final next = widget.initialAppearance['modular'];
    if (next != null &&
        !identical(next, oldWidget.initialAppearance['modular'])) {
      _appearance = _readAppearance();
      _appearanceChanged = false;
    }
  }

  CharacterAppearanceProfile _readAppearance() {
    final rawModular = widget.initialAppearance['modular'];
    return rawModular is Map
        ? CharacterAppearanceProfile.fromJson(
            Map<String, Object?>.from(rawModular),
          )
        : CharacterAppearanceProfile.fromJson(widget.initialAppearance);
  }

  Map<String, Object?> get initialAppearance => widget.initialAppearance;
  ValueChanged<Map<String, Object?>> get onComplete => widget.onComplete;
  String? get screenTitle => widget.screenTitle;
  String? get screenDescription => widget.screenDescription;
  String? get characterName => widget.characterName;
  String? get characterDescription => widget.characterDescription;
  String? get futureCharacterLabel => widget.futureCharacterLabel;
  String? get continueLabel => widget.continueLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = screenTitle ?? l10n.character_selection_title;
    final description =
        screenDescription ?? l10n.character_selection_description;
    final name = characterName ?? l10n.character_selection_name;
    final bio =
        characterDescription ?? l10n.character_selection_character_description;
    final future =
        futureCharacterLabel ?? l10n.character_selection_future_label;
    final continueText = continueLabel ?? l10n.character_selection_continue;

    if (_editorActive) {
      return C01RigEditorPanel(
        onExit: () => setState(() => _editorActive = false),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            return Stack(
              key: const Key('character-selection-game-screen'),
              fit: StackFit.expand,
              children: [
                const _CharacterBackdrop(),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 44 : 22,
                    vertical: wide ? 20 : 16,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(context, wide),
                      const SizedBox(height: 8),
                      Expanded(
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _buildStage(name, wide: true),
                                  ),
                                  const SizedBox(width: 26),
                                  Expanded(
                                    flex: 5,
                                    child: SingleChildScrollView(
                                      child: _buildDetails(
                                        title: title,
                                        description: description,
                                        bio: bio,
                                        future: future,
                                        continueText: continueText,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _buildStage(name, wide: false),
                                    const SizedBox(height: 8),
                                    _buildDetails(
                                      title: title,
                                      description: description,
                                      bio: bio,
                                      future: future,
                                      continueText: continueText,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 6),
                      _buildFooter(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool wide) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 290 : 220),
            child: ComicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.eco_rounded, color: scheme.primary, size: 19),
                  const SizedBox(width: 8),
                  Flexible(
                    child:
                        // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                        Text(
                          'GROWCRAFTER  /  ACADEMY',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 11,
                            letterSpacing: 1.1,
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        if (wide)
          TextButton(
            key: const Key('open-c01-rig-editor'),
            onPressed: () => setState(() => _editorActive = !_editorActive),
            child: Text(_editorActive ? 'EDITOR SCHLIESSEN' : 'EDITOR-MODUS'),
          ),
        if (wide)
          // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
          Text(
            'CHARAKTER ERSTELLEN     •     01 / 04',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        if (!wide)
          IconButton(
            key: const Key('open-c01-rig-editor'),
            tooltip: _editorActive
                ? 'Editor schließen'
                : 'Editor-Modus aktivieren',
            onPressed: () => setState(() => _editorActive = !_editorActive),
            icon: const Icon(Icons.tune),
          ),
      ],
    );
  }

  Widget _buildStage(String name, {required bool wide}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spriteHeight = wide ? 280.0 : 190.0;
    final podium = theme.brightness == Brightness.dark
        ? const Color(0xFF354238)
        : const Color(0xFFE0C7A1);
    return SizedBox(
      key: const Key('c01-character-preview'),
      width: double.infinity,
      height: wide ? 500 : 330,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.debugGrid)
            const Positioned.fill(
              child: CustomPaint(
                key: Key('c01-character-calibration-grid'),
                painter: _CharacterCalibrationGridPainter(),
              ),
            ),
          Positioned(
            bottom: 30,
            child: Container(
              width: wide ? 350 : 260,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.all(
                  Radius.elliptical(180, 22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.onSurface.withValues(alpha: 0.16),
                    blurRadius: 22,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            child: Container(
              width: wide ? 350 : 260,
              height: wide ? 350 : 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    scheme.primary.withValues(alpha: 0.23),
                    scheme.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 22,
            child: Container(
              width: wide ? 350 : 260,
              height: 20,
              decoration: BoxDecoration(
                color: podium,
                border: Border.all(color: scheme.outline, width: 2),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: scheme.outline,
                    offset: const Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 10,
            child: ComicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              radius: 12,
              child:
                  // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                  Text(
                    'SPIELBARER CHARAKTER',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  ),
            ),
          ),
          Positioned(
            bottom: 28,
            child: SizedBox(
              key: const Key('c01-character-preview-viewport'),
              height: spriteHeight,
              width: spriteHeight * (100 / 220),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Opacity(
                    opacity: 0.001,
                    child: C01CharacterSprite(idleAnimation: true),
                  ),
                  Modular3DCharacterSprite(appearance: _appearance),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 4,
            child: Text(
              name.toUpperCase(),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
                shadows: [
                  Shadow(
                    color: scheme.surface.withValues(alpha: 0.9),
                    blurRadius: 5,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails({
    required String title,
    required String description,
    required String bio,
    required String future,
    required String continueText,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
          Text(
            'DEIN ABENTEUER BEGINNT',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.7,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 20),
          ComicPanel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_pin_circle, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child:
                          // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                          Text(
                            'DEIN GROWER',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                    ),
                    const _StatusChip(label: 'MVP'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  bio,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: scheme.onSurfaceVariant,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        future,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildWardrobeControls(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              key: const Key('character-selection-continue'),
              onPressed: () => onComplete({
                ...initialAppearance,
                if (_appearanceChanged) 'modular': _appearance.toJson(),
                'characterId': C01CharacterSprite.characterId,
              }),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      continueText.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWardrobeControls() {
    const options = <WardrobeSlot, List<String>>{
      WardrobeSlot.hair: ['short_hair', 'long_hair', 'curly_hair'],
      WardrobeSlot.top: ['grower_hoodie', 'work_shirt', 'botanical_tee'],
      WardrobeSlot.bottom: ['work_pants', 'jeans', 'shorts'],
      WardrobeSlot.shoes: ['sneakers', 'boots', 'work_shoes'],
      WardrobeSlot.accessory: ['none', 'cap', 'glasses'],
      WardrobeSlot.chestBadge: ['none', 'growcrafter_badge'],
      WardrobeSlot.shirtPrint: ['none', 'leaf_print'],
    };
    const labels = <WardrobeSlot, String>{
      WardrobeSlot.hair: 'Frisur',
      WardrobeSlot.top: 'Oberteil',
      WardrobeSlot.bottom: 'Hose',
      WardrobeSlot.shoes: 'Schuhe',
      WardrobeSlot.accessory: 'Accessoire',
      WardrobeSlot.chestBadge: 'Brustabzeichen',
      WardrobeSlot.shirtPrint: 'Shirt-Print',
    };
    return ComicPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        key: const Key('character-wardrobe-controls'),
        tilePadding: EdgeInsets.zero,
        title:
            // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
            const Text(
              'OUTFIT ANPASSEN',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child:
                // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                Text(
                  'Körperform',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
          ),
          _buildColorChoice(
            label: 'Hautton',
            selectedColor: _appearance.skinTone,
            colors: const [0xFFF2C8A8, 0xFFE0AE8A, 0xFFB97D5B, 0xFF80523D],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(skinTone: color);
            }),
          ),
          _buildColorChoice(
            label: 'Haarfarbe',
            selectedColor: _appearance.hairColor,
            colors: const [0xFF2C1D18, 0xFF493329, 0xFF8A5A36, 0xFFD1A85A],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(hairColor: color);
            }),
          ),
          _buildColorChoice(
            label: 'Oberteilfarbe',
            selectedColor: _appearance.topColor,
            colors: const [0xFF527A54, 0xFF344A63, 0xFF9A5A45, 0xFFE1B95B],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(topColor: color);
            }),
          ),
          _buildColorChoice(
            label: 'Hosenfarbe',
            selectedColor: _appearance.bottomColor,
            colors: const [0xFF344A63, 0xFF282F3A, 0xFF74523B, 0xFF527A54],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(bottomColor: color);
            }),
          ),
          _buildColorChoice(
            label: 'Schuhfarbe',
            selectedColor: _appearance.shoeColor,
            colors: const [0xFF392F2B, 0xFF202020, 0xFF8B5E3C, 0xFF344A63],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(shoeColor: color);
            }),
          ),
          _buildColorChoice(
            label: 'Akzentfarbe',
            selectedColor: _appearance.accentColor,
            colors: const [0xFFE1B95B, 0xFF6C8F6A, 0xFFB85D49, 0xFF344A63],
            onSelected: (color) => setState(() {
              _appearanceChanged = true;
              _appearance = _appearance.copyWith(accentColor: color);
            }),
          ),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('wardrobe-body-male'),
                label:
                    // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                    const Text('Männlich'),
                selected: _appearance.bodyType == CharacterBodyType.male,
                onSelected: (_) => setState(() {
                  _appearanceChanged = true;
                  _appearance = _appearance.copyWith(
                    bodyType: CharacterBodyType.male,
                  );
                }),
              ),
              ChoiceChip(
                key: const Key('wardrobe-body-female'),
                label:
                    // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                    const Text('Weiblich'),
                selected: _appearance.bodyType == CharacterBodyType.female,
                onSelected: (_) => setState(() {
                  _appearanceChanged = true;
                  _appearance = _appearance.copyWith(
                    bodyType: CharacterBodyType.female,
                  );
                }),
              ),
            ],
          ),
          for (final entry in options.entries)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels[entry.key]!,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: [
                      for (final item in entry.value)
                        ChoiceChip(
                          key: Key('wardrobe-${entry.key.name}-$item'),
                          label: Text(item.replaceAll('_', ' ').toUpperCase()),
                          selected:
                              (_appearance.selectedItemIds[entry.key] ??
                                  (entry.key == WardrobeSlot.chestBadge
                                      ? _appearance.chestBadgeId
                                      : null)) ==
                              item,
                          onSelected: (_) {
                            final selected = Map<WardrobeSlot, String>.from(
                              _appearance.selectedItemIds,
                            );
                            if (item == 'none') {
                              selected.remove(entry.key);
                            } else {
                              selected[entry.key] = item;
                            }
                            setState(() {
                              _appearanceChanged = true;
                              _appearance = _appearance.copyWith(
                                selectedItemIds: selected,
                                chestBadgeId:
                                    entry.key == WardrobeSlot.chestBadge
                                    ? (item == 'none' ? null : item)
                                    : null,
                                clearChestBadge:
                                    entry.key == WardrobeSlot.chestBadge &&
                                    item == 'none',
                              );
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildColorChoice({
    required String label,
    required int selectedColor,
    required List<int> colors,
    required ValueChanged<int> onSelected,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: Theme.of(context).textTheme.labelMedium),
          ),
          Expanded(
            child: Wrap(
              spacing: 10,
              children: [
                for (final color in colors)
                  Tooltip(
                    message: '#${color.toRadixString(16).toUpperCase()}',
                    child: GestureDetector(
                      key: Key('wardrobe-color-$label-$color'),
                      onTap: () => onSelected(color),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color == selectedColor
                                ? scheme.primary
                                : scheme.outline,
                            width: color == selectedColor ? 3 : 1,
                          ),
                        ),
                        child: color == selectedColor
                            ? Icon(
                                Icons.check,
                                size: 15,
                                color: Color(color).computeLuminance() > 0.5
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.spa_outlined, color: scheme.primary, size: 15),
            const SizedBox(width: 7),
            // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
            Text(
              'GROW. LEARN. BUILD YOUR LEGACY.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        if (widget.onOpenCharacterDesigner != null)
          TextButton.icon(
            key: const Key('onboarding-open-character-designer'),
            onPressed: widget.onOpenCharacterDesigner,
            icon: const Icon(Icons.checkroom_outlined),
            label:
                // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
                const Text('Kleiderschrank öffnen'),
          ),
        // l10n-ignore: Onboarding character screen label/brand copy pending ARB extraction
        Text(
          'GROWCRAFTER ACADEMY',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Theme.of(context).colorScheme.outline),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.onPrimary,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
      ),
    ),
  );
}

class _CharacterBackdrop extends StatelessWidget {
  const _CharacterBackdrop();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.surface,
            theme.scaffoldBackgroundColor,
            scheme.surface,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: -110,
            top: 90,
            child: _GlowOrb(
              size: 360,
              color: scheme.primary.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            right: -120,
            bottom: -180,
            child: _GlowOrb(
              size: 480,
              color: scheme.secondary.withValues(alpha: 0.14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Diagnostic grid for precise visual feedback on C01 proportions and joints.
/// Small squares are 10 logical pixels; emphasized lines are 50px apart.
class _CharacterCalibrationGridPainter extends CustomPainter {
  const _CharacterCalibrationGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const minorStep = 10.0;
    const majorStep = 50.0;
    final minor = Paint()
      ..color = const Color(0x337F9B83)
      ..strokeWidth = 0.55;
    final major = Paint()
      ..color = const Color(0x668FAE91)
      ..strokeWidth = 0.9;
    final axis = Paint()
      ..color = const Color(0x99D4DDAF)
      ..strokeWidth = 1.1;

    for (var x = 0.0; x <= size.width; x += minorStep) {
      final isMajor = x % majorStep == 0;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        isMajor ? major : minor,
      );
    }
    for (var y = 0.0; y <= size.height; y += minorStep) {
      final isMajor = y % majorStep == 0;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        isMajor ? major : minor,
      );
    }

    final centerX = size.width / 2;
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, size.height), axis);
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axis,
    );

    const labelStyle = TextStyle(
      color: Color(0xFFD8E1D1),
      fontSize: 8,
      fontWeight: FontWeight.w700,
      shadows: [Shadow(color: Color(0xCC101A17), blurRadius: 2)],
    );
    for (var x = 0.0; x <= size.width; x += majorStep) {
      final text = TextPainter(
        text: TextSpan(text: x.toInt().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x + 2, 2));
    }
    for (var y = 0.0; y <= size.height; y += majorStep) {
      final text = TextPainter(
        text: TextSpan(text: y.toInt().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(2, y + 2));
    }

    final legend = TextPainter(
      text: const TextSpan(
        text: 'GRID 10 px  |  MAJOR 50 px',
        style: TextStyle(
          color: Color(0xFFE1E9D7),
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
          shadows: [Shadow(color: Color(0xEE101A17), blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 8);
    legend.paint(canvas, Offset(4, size.height - legend.height - 4));
  }

  @override
  bool shouldRepaint(covariant _CharacterCalibrationGridPainter oldDelegate) =>
      false;
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}
