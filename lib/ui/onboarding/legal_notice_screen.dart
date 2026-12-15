import 'package:growcrafter_academy/core/legal/cang_rules.dart';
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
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
                      _t(context, 'Rechtlicher Hinweis', 'Legal notice'),
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _t(context, 'Sprache', 'Language'),
                      style: theme.textTheme.titleMedium,
                    ),
                    ValueListenableBuilder<Locale?>(
                      valueListenable: widget.selectedLocale,
                      builder: (context, selectedLocale, _) {
                        final currentLocale =
                            selectedLocale ?? Localizations.localeOf(context);
                        return DropdownButton<Locale>(
                          value: currentLocale.languageCode == 'en'
                              ? const Locale('en')
                              : const Locale('de'),
                          items: const [
                            DropdownMenuItem(
                              value: Locale('de'),
                              child: Text('Deutsch'),
                            ),
                            DropdownMenuItem(
                              value: Locale('en'),
                              child: Text('English'),
                            ),
                          ],
                          onChanged: (locale) {
                            if (locale != null) {
                              widget.selectedLocale.value = locale;
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      _t(
                        context,
                        'GrowCrafter Academy bildet ein virtuelles Szenario in Deutschland ab. Die dargestellten Regeln orientieren sich am Konsumcannabisgesetz (KCanG).',
                        'GrowCrafter Academy depicts a virtual scenario in Germany. The rules shown are based on the German Consumer Cannabis Act (KCanG).',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      _t(
                        context,
                        'Rechtsstand dieser Lernspiel-Version: $legalStatusDate. Gesetze können sich ändern. Maßgeblich sind ausschließlich die jeweils geltenden amtlichen Regelungen.',
                        'Legal reference date for this learning-game version: $legalStatusDate. Laws can change. Only the currently applicable official rules are authoritative.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _notice(
                      context,
                      _t(
                        context,
                        'Die App ist ein Lernspiel und keine Rechts- oder Gesundheitsberatung. Sie fordert nicht zu rechtswidrigen Handlungen auf und ersetzt keine Prüfung der geltenden Vorschriften.',
                        'This app is an educational game, not legal or health advice. It does not encourage unlawful activity and does not replace checking the applicable rules.',
                      ),
                    ),
                    const SizedBox(height: 20),
                    CheckboxListTile(
                      key: const Key('legal-notice-acknowledgement'),
                      value: _understood,
                      onChanged: (value) =>
                          setState(() => _understood = value ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        _t(
                          context,
                          'Ich habe den Hinweis gelesen und verstanden.',
                          'I have read and understood this notice.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const Key('legal-notice-continue'),
                      onPressed: _understood ? widget.onAccept : null,
                      child: Text(_t(context, 'Weiter', 'Continue')),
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

  Widget _notice(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodyLarge,
  );
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
