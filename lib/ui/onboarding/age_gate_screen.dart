import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// First-run age confirmation. It stores no birth date or age value.
class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({required this.onConfirm, super.key});

  final VoidCallback onConfirm;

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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ComicPanel(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline, size: 52, color: colors.error),
                      const SizedBox(height: 20),
                      Text(
                        AppLocalizations.of(context)!
                            .age_gate_growcrafter_academy_is_available_to,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context)!
                            .age_gate_no_age_information_has_been,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        key: const Key('age-decline-back'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            ComicPalette.minimumTouchSize,
                          ),
                          side: const BorderSide(
                            color: ComicPalette.ink,
                            width: ComicPalette.outlineWidth,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => setState(() => _declined = false),
                        child: Text(
                          AppLocalizations.of(context)!.age_gate_back,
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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ComicPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 56,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(context)!.age_gate_age_confirmation,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!
                          .age_gate_this_learning_game_is_intended,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      key: const Key('age-confirm-18'),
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
                      onPressed: widget.onConfirm,
                      child: Text(
                        AppLocalizations.of(context)!.age_gate_i_am_at_least_18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('age-decline'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          ComicPalette.minimumTouchSize,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => setState(() => _declined = true),
                      child: Text(
                        AppLocalizations.of(context)!.age_gate_no_i_am_under_18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!
                          .age_gate_no_date_of_birth_is,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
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
