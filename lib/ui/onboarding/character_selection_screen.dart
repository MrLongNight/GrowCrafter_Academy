import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_button.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

/// First-run identity screen for the one playable MVP character.
///
/// Text parameters are temporary integration points for GPT-G5 localization.
/// TODO_ARB: Replace the fallback copy with dedicated character-selection
/// keys once both ARB files are updated.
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

  /// Optional localized screen heading supplied during the ARB hand-off.
  final String? screenTitle;

  /// Optional localized screen description.
  final String? screenDescription;

  /// Optional localized label for the fixed MVP character.
  final String? characterName;

  /// Optional localized character description.
  final String? characterDescription;

  /// Optional localized preview-slot notice for later characters.
  final String? futureCharacterLabel;

  /// Optional localized continuation label.
  final String? continueLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AcademyTheme.wallBeige,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ComicTabletFrame(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (screenTitle != null)
                      Text(
                        screenTitle!,
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      )
                    else
                      Text(
                        l10n.app_shell_title,
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    if (screenDescription != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        screenDescription!,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 20),
                    ComicPanel(
                      key: const Key('character-selection-fixed-card'),
                      backgroundColor: ComicPalette.paper,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 144,
                            height: 184,
                            decoration: BoxDecoration(
                              color: ComicPalette.wood,
                              border: Border.all(
                                color: ComicPalette.ink,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.face_retouching_natural_outlined,
                                size: 108,
                                color: ComicPalette.paperLight,
                              ),
                            ),
                          ),
                          if (characterName != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              characterName!,
                              style: textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (characterDescription != null) ...[
                            const SizedBox(height: 8),
                            ComicSpeechBubble(
                              child: Text(
                                characterDescription!,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    ComicPanel(
                      backgroundColor: ComicPalette.paperLight,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_clock_outlined,
                            color: ComicPalette.ink,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              futureCharacterLabel ??
                                  l10n.academy_nav_unavailable,
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    ComicButton(
                      key: const Key('character-selection-continue'),
                      onPressed: () => onComplete({
                        ...initialAppearance,
                        'characterId': 'mvp_grower',
                      }),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_forward_rounded),
                          const SizedBox(width: 8),
                          Text(continueLabel ?? l10n.legal_notice_continue),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
