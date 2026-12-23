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
        child: SingleChildScrollView(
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
                      AppLocalizations.of(context)!.legal_notice_legal_notice,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!
                          .settings_screen_language_label,
                      style: theme.textTheme.titleMedium,
                    ),
                    ValueListenableBuilder<Locale?>(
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
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      AppLocalizations.of(context)!
                          .legal_notice_growcrafter_academy_depicts_a_virtual,
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      AppLocalizations.of(context)!
                          .legal_notice_legal_reference_date_for_this(
                            legalStatusDate,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      AppLocalizations.of(context)!
                          .legal_notice_this_app_is_an_educational,
                    ),
                    const SizedBox(height: 20),
                    CheckboxListTile(
                      key: const Key('legal-notice-acknowledgement'),
                      value: _understood,
                      onChanged: (value) =>
                          setState(() => _understood = value ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      minVerticalPadding: 12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(
                          color: ComicPalette.ink,
                          width: 1.5,
                        ),
                      ),
                      title: Text(
                        AppLocalizations.of(context)!
                            .legal_notice_i_have_read_and_understood,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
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
                      child: Text(
                        AppLocalizations.of(context)!.legal_notice_continue,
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

  Widget _notice(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);
}
