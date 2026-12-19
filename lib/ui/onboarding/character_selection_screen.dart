import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/ui/onboarding/c01_rig_editor_panel.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First-run identity screen for the one playable MVP character.
///
/// The screen uses the game's dark comic palette and presents C01 as a
/// full-body character reveal rather than a settings card.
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
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  bool _editorActive = false;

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
      backgroundColor: const Color(0xFF14221D),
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
                                    child: _buildDetails(
                                      title: title,
                                      description: description,
                                      bio: bio,
                                      future: future,
                                      continueText: continueText,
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

  Widget _buildHeader(BuildContext context, bool wide) => Row(
    children: [
      Container(
        width: wide ? 280 : 220,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF263B31),
          border: Border.all(color: const Color(0xFF78916F), width: 1.4),
          borderRadius: BorderRadius.circular(9),
        ),
        child:
          // l10n-ignore: fixed game brand in the HUD.
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, color: Color(0xFFB5D58B), size: 19),
              SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child:
                    // l10n-ignore: fixed game brand in the HUD.
                    const Text(
                      'GROWCRAFTER  /  ACADEMY',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFE9E6D6),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
              ),
            ],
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
      if (!wide)
        IconButton(
          key: const Key('open-c01-rig-editor'),
          tooltip: _editorActive ? 'Editor schließen' : 'Editor-Modus aktivieren',
          onPressed: () => setState(() => _editorActive = !_editorActive),
          icon: const Icon(Icons.tune, color: Color(0xFFB7C4B5)),
        ),
    ],
  );

  Widget _buildStage(String name, {required bool wide}) {
    if (_editorActive) {
      return SizedBox(
        key: const Key('c01-character-preview'),
        width: double.infinity,
        height: wide ? 500 : 330,
        child: const C01RigEditorPanel(),
      );
    }
    // The source is a tall 260:760 sprite. Keep its display size below the
    // source's effective resolution so it stays crisp and clears the HUD.
    final spriteHeight = wide ? 280.0 : 190.0;
    return SizedBox(
      key: const Key('c01-character-preview'),
      width: double.infinity,
      height: wide ? 500 : 330,
      child: Stack(
        alignment: Alignment.center,
        children: [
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
                color: const Color(0x99070E0B),
                borderRadius: const BorderRadius.all(
                  Radius.elliptical(180, 22),
                ),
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
            bottom: 40,
            child: Container(
              width: wide ? 350 : 260,
              height: wide ? 350 : 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFB4C77B).withValues(alpha: 0.22),
                    const Color(0xFFB4C77B).withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
            bottom: 28,
            child: SizedBox(
              key: const Key('c01-character-preview-viewport'),
              height: spriteHeight,
              width: spriteHeight * (260 / 760),
              child: const C01CharacterSprite(idleAnimation: true),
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
  }

  Widget _buildDetails({
    required String title,
    required String description,
    required String bio,
    required String future,
    required String continueText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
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
            title,
            style: const TextStyle(
              color: Color(0xFFF5EBD0),
              fontSize: 30,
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
                    // l10n-ignore: fixed game HUD label.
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
              onPressed: () => onComplete({
                ...initialAppearance,
                'characterId': C01CharacterSprite.characterId,
              }),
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
                  Flexible(
                    child: Text(
                      continueText.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.3,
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

  Widget _buildFooter() => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.spa_outlined, color: Color(0xFF849C77), size: 15),
            SizedBox(width: 7),
            // l10n-ignore: fixed game slogan.
            Text(
              'GROW. LEARN. BUILD YOUR LEGACY.',
              style: TextStyle(
                color: Color(0xFF849C77),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        // l10n-ignore: fixed game brand in the footer.
        const Text(
          'GROWCRAFTER ACADEMY',
          style: TextStyle(
            color: Color(0xFF849C77),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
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

class _CharacterBackdrop extends StatelessWidget {
  const _CharacterBackdrop();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF263B30), Color(0xFF182A22), Color(0xFF101A17)],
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
                  const Color(0xFF314437).withValues(alpha: 0),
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

    final labelStyle = const TextStyle(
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
