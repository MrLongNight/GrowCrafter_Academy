import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First-run identity screen for the one playable MVP character.
///
/// The screen is presented as an in-world character reveal rather than a
/// settings form. It adapts between a landscape game layout and a portrait
/// layout while keeping the selected character and save identity unchanged.
class CharacterSelectionScreen extends StatelessWidget {
  const CharacterSelectionScreen({
    required this.initialAppearance,
    required this.onComplete,
    this.screenTitle,
    this.screenDescription,
    this.characterName,
    this.characterDescription,
    this.futureCharacterLabel,
    this.continueLabel,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = screenTitle ?? l10n.character_selection_title;
    final description =
        screenDescription ?? l10n.character_selection_description;
    final name = characterName ?? l10n.character_selection_name;
    final bio = characterDescription ?? l10n.character_selection_character_description;
characterDescription ??
        l10n.character_selection_character_description;
    final future = futureCharacterLabel ?? l10n.character_selection_future_label;
        l10n.character_selection_future_label;
    final continueText = continueLabel ?? l10n.character_selection_continue;
continueLabel ?? l10n.character_selection_continue;

    return Scaffold(
      backgroundColor: const Color(0xFF14221D),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            return Stack(
              key: const Key('character-selection-game-screen'),
              fit: StackFit.expand,
              children: [
                const _CharacterSelectBackdrop(),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 44 : 22,
                    vertical: wide ? 20 : 16,
                  ),
                  child: Column(
                    children: [
                      _TopGameBar(title: title, wide: wide),
                      const SizedBox(height: 8),
                      Expanded(
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _CharacterStage(
                                      wide: true,
                                      name: name,
                                    ),
                                  ),
                                  const SizedBox(width: 26),
                                  Expanded(
                                    flex: 5,
                                    child: _CharacterDetails(
                                      description: description,
                                      name: name,
                                      bio: bio,
                                      future: future,
                                      continueText: continueText,
                                      onContinue: () => onComplete({
                                        ...initialAppearance,
                                        'characterId':
                                            C01CharacterSprite.characterId,
                                      }),
                                      wide: true,
                                    ),
                                  ),
                                ],
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _CharacterStage(wide: false, name: name),
                                    const SizedBox(height: 8),
                                    _CharacterDetails(
                                      description: description,
                                      name: name,
                                      bio: bio,
                                      future: future,
                                      continueText: continueText,
                                      onContinue: () => onComplete({
                                        ...initialAppearance,
                                        'characterId':
                                            C01CharacterSprite.characterId,
                                      }),
                                      wide: false,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 6),
                      const _BottomGameBar(),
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
}

class _TopGameBar extends StatelessWidget {
  const _TopGameBar({required this.title, required this.wide});

  final String title;
  final bool wide;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF263B31),
          border: Border.all(color: const Color(0xFF78916F), width: 1.4),
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_rounded, color: Color(0xFFB5D58B), size: 19),
            SizedBox(width: 8),
            // l10n-ignore: fixed game brand in the HUD.
            Text(
              'GROWCRAFTER  /  ACADEMY',
              style: TextStyle(
                color: Color(0xFFE9E6D6),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
      const Spacer(),
      if (wide)
        // l10n-ignore: fixed game progression label in the HUD.
        const Text(
          'CHARAKTER ERSTELLEN     •     01 / 04',
          style: TextStyle(
            color: Color(0xFFB7C4B5),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      if (!wide) const Icon(Icons.more_horiz, color: Color(0xFFB7C4B5)),
        const Icon(Icons.more_horiz, color: Color(0xFFB7C4B5)),
    ],
  );
}

class _CharacterStage extends StatelessWidget {
  const _CharacterStage({required this.wide, required this.name});

  final bool wide;
  final String name;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight.isFinite
          ? constraints.maxHeight
          : 340.0;
      final spriteHeight = (height * (wide ? 0.88 : 0.72))
          .clamp(220.0, wide ? 470.0 : 340.0)
          .toDouble();
      return SizedBox(
        width: double.infinity,
        height: wide ? 500 : 330,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: height * 0.08,
              child: Container(
                width: wide ? 330 : 230,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0x99070E0B),
                  borderRadius: BorderRadius.all(Radius.elliptical(180, 22)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 28,
                      spreadRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xCC293F32),
                  border: Border.all(color: const Color(0xFF8DA56D)),
                  borderRadius: BorderRadius.circular(6),
                ),
                // l10n-ignore: fixed game-world marker.
                child: const Text(
                  'SPIELBARER CHARAKTER',
                  style: TextStyle(
                    color: Color(0xFFE3E9D1),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: height * 0.08,
              child: Container(
                width: wide ? 350 : 260,
                height: wide ? 350 : 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFB4C77B).withValues(alpha: 0.22),
                      const Color(0xFFB4C77B).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: height * 0.10,
              child: SizedBox(
                height: spriteHeight,
                width: spriteHeight * 0.68,
                key: const Key('c01-character-preview'),
                child: const C01CharacterSprite(),
              ),
            ),
            Positioned(
              bottom: 4,
              child: Text(
                name.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFF2E8C9),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: Colors.black87,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _CharacterDetails extends StatelessWidget {
  const _CharacterDetails({
    required this.description,
    required this.name,
    required this.bio,
    required this.future,
    required this.continueText,
    required this.onContinue,
    required this.wide,
  });

  final String description;
  final String name;
  final String bio;
  final String future;
  final String continueText;
  final VoidCallback onContinue;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // l10n-ignore: fixed game-world section marker.
        const Text(
          'DEIN ABENTEUER BEGINNT',
          style: TextStyle(
            color: Color(0xFFB9D18D),
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: TextStyle(
            color: const Color(0xFFF5EBD0),
            fontSize: wide ? 34 : 27,
            fontWeight: FontWeight.w900,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: const TextStyle(
            color: Color(0xFFB9C8B8),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xCC24372E),
            border: Border.all(color: const Color(0xFF526B52), width: 1.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.person_pin_circle, color: Color(0xFFB9D18D)),
                  SizedBox(width: 8),
                  Text(
                    'DEIN GROWER',
                    style: TextStyle(
                      color: Color(0xFFE8E8D4),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      fontSize: 11,
                    ),
                  ),
                  Spacer(),
                  _StatusChip(label: 'MVP'),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                bio,
                style: const TextStyle(
                  color: Color(0xFFD4DDCD),
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF9BAA96),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      future,
                      style: const TextStyle(
                        color: Color(0xFF9BAA96),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            key: const Key('character-selection-continue'),
            onPressed: onContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB4D17D),
              foregroundColor: const Color(0xFF17251D),
              elevation: 5,
              shadowColor: const Color(0x99000000),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: const BorderSide(color: Color(0xFFE0E8B4), width: 1.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  continueText.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward_rounded),
              ],
            ),
          ),
        ),
      ],
    );
    return wide
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: content,
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: content,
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
      color: const Color(0xFF506A3F),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
      ),
    ),
  );
}

class _BottomGameBar extends StatelessWidget {
  const _BottomGameBar();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Icon(Icons.spa_outlined, color: Color(0xFF849C77), size: 15),
      SizedBox(width: 7),
      Text(
        'GROW. LEARN. BUILD YOUR LEGACY.',
        style: TextStyle(
          color: Color(0xFF849C77),
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
      Spacer(),
      Text(
        'GROWCRAFTER ACADEMY',
        style: TextStyle(
          color: Color(0xFF849C77),
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    ],
  );
}

class _CharacterSelectBackdrop extends StatelessWidget {
  const _CharacterSelectBackdrop();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF263B30),
          Color(0xFF182A22),
          Color(0xFF101A17),
        ],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: -110,
          top: 90,
          child: _GlowOrb(size: 360, color: Color(0x1C9FBF72)),
        ),
        Positioned(
          right: -120,
          bottom: -180,
          child: _GlowOrb(size: 480, color: Color(0x1C80A76B)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 88,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF314437).withValues(alpha: 0.0),
                  const Color(0xFF0B120F).withValues(alpha: 0.75),
                ],
              ),
              border: const Border(top: BorderSide(color: Color(0x335E7858))),
            ),
          ),
        ),
      ],
    ),
  );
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
