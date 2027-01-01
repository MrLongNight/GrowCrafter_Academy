import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// First-run legal and educational-purpose notice.
class LegalNoticeScreen extends StatefulWidget {
  const LegalNoticeScreen({
    required this.onAccept,
    required this.selectedLocale,
    super.key,
  });

  final VoidCallback onAccept;
  final ValueNotifier<Locale?> selectedLocale;

  @override
  State<LegalNoticeScreen> createState() => _LegalNoticeScreenState();
}

class _LegalNoticeScreenState extends State<LegalNoticeScreen> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final l10n = AppLocalizations.of(context)!;
            final isLandscape = constraints.maxWidth >= 600;
            final compact = constraints.maxHeight < 480;
            final languagePicker = ValueListenableBuilder<Locale?>(
              valueListenable: widget.selectedLocale,
              builder: (context, selectedLocale, _) {
                final locale =
                    selectedLocale ?? Localizations.localeOf(context);
                return DropdownButton<Locale>(
                  key: const Key('legal-notice-language'),
                  isExpanded: true,
                  underline: Container(
                    height: ComicPalette.outlineWidth,
                    color: ComicPalette.ink,
                  ),
                  value: locale.languageCode == 'en'
                      ? const Locale('en')
                      : const Locale('de'),
                  items: const [
                    DropdownMenuItem(
                      value: Locale('de'),
                      // l10n-ignore: proper language name in the locale selector.
                      child: Text('Deutsch'),
                    ),
                    DropdownMenuItem(
                      value: Locale('en'),
                      // l10n-ignore: proper language name in the locale selector.
                      child: Text('English'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      widget.selectedLocale.value = value;
                    }
                  },
                );
              },
            );
            final checkbox = CheckboxListTile(
              key: const Key('legal-notice-acknowledgement'),
              value: _understood,
              onChanged: (value) =>
                  setState(() => _understood = value ?? false),
              dense: compact,
              contentPadding: EdgeInsets.symmetric(horizontal: compact ? 8 : 0),
              controlAffinity: ListTileControlAffinity.leading,
              minVerticalPadding: compact ? 4 : 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: ComicPalette.ink, width: 1.5),
              ),
              title: Text(
                l10n.legal_notice_i_have_read_and_understood,
                style: compact ? theme.textTheme.bodyMedium : null,
              ),
            );
            final continueButton = FilledButton(
              key: const Key('legal-notice-continue'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  ComicPalette.minimumTouchSize,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(
                    color: ComicPalette.ink,
                    width: ComicPalette.outlineWidth,
                  ),
                ),
              ),
              onPressed: _understood ? widget.onAccept : null,
              child: Text(l10n.legal_notice_continue),
            );

            if (isLandscape) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: ComicPanel(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.gavel_outlined,
                                        size: 28,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          l10n.legal_notice_legal_notice,
                                          style: theme.textTheme.titleLarge,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  _notice(
                                    context,
                                    l10n.legal_notice_growcrafter_academy_depicts_a_virtual,
                                    compact: compact,
                                  ),
                                  const SizedBox(height: 6),
                                  _notice(
                                    context,
                                    l10n.legal_notice_legal_reference_date_for_this(
                                      legalStatusDate,
                                    ),
                                    compact: compact,
                                  ),
                                  const SizedBox(height: 6),
                                  _notice(
                                    context,
                                    l10n.legal_notice_this_app_is_an_educational,
                                    compact: compact,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 5,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.settings_screen_language_label,
                                  style: theme.textTheme.titleSmall,
                                ),
                                languagePicker,
                                const SizedBox(height: 10),
                                checkbox,
                                const SizedBox(height: 10),
                                continueButton,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ComicPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.gavel_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.legal_notice_legal_notice,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settings_screen_language_label,
                          style: theme.textTheme.titleMedium,
                        ),
                        languagePicker,
                        const SizedBox(height: 12),
                        _notice(
                          context,
                          l10n.legal_notice_growcrafter_academy_depicts_a_virtual,
                        ),
                        const SizedBox(height: 12),
                        _notice(
                          context,
                          l10n.legal_notice_legal_reference_date_for_this(
                            legalStatusDate,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _notice(
                          context,
                          l10n.legal_notice_this_app_is_an_educational,
                        ),
                        const SizedBox(height: 20),
                        checkbox,
                        const SizedBox(height: 12),
                        continueButton,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _notice(BuildContext context, String text, {bool compact = false}) =>
      Text(
        text,
        style: compact
            ? Theme.of(context).textTheme.bodyMedium
            : Theme.of(context).textTheme.bodyLarge,
      );
}
