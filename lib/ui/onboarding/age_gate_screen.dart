import 'package:material_ui/material_ui.dart';

/// First-run age confirmation. It stores no birth date or age value.
class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({
    required this.onConfirm,
    required this.onDecline,
    super.key,
  });

  final VoidCallback onConfirm;
  final VoidCallback onDecline;

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  bool _declined = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_declined) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 52, color: colors.error),
                    const SizedBox(height: 20),
                    Text(
                      _t(
                        context,
                        'GrowCrafter Academy ist erst ab 18 Jahren verfügbar.',
                        'GrowCrafter Academy is available to adults aged 18 or over.',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _t(
                        context,
                        'Es wurden keine Altersdaten gespeichert.',
                        'No age information has been saved.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => setState(() => _declined = false),
                      child: Text(_t(context, 'Zurück', 'Back')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.verified_user_outlined, size: 56, color: colors.primary),
                  const SizedBox(height: 24),
                  Text(
                    _t(context, 'Altersbestätigung', 'Age confirmation'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _t(
                      context,
                      'Dieses Lernspiel richtet sich ausschließlich an Erwachsene. Bitte bestätige, dass du mindestens 18 Jahre alt bist.',
                      'This learning game is intended for adults only. Please confirm that you are at least 18 years old.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    key: const Key('age-confirm-18'),
                    onPressed: widget.onConfirm,
                    child: Text(
                      _t(context, 'Ich bin mindestens 18 Jahre alt', 'I am at least 18 years old'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    key: const Key('age-decline'),
                    onPressed: () => setState(() => _declined = true),
                    child: Text(_t(context, 'Nein, ich bin unter 18', 'No, I am under 18')),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _t(
                      context,
                      'Es wird kein Geburtsdatum abgefragt. Gespeichert wird ausschließlich die Bestätigung mit Zeitstempel.',
                      'No date of birth is requested. Only the confirmation and its timestamp are stored.',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
