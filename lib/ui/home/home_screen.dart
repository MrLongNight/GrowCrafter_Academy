import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First screen of the Academy.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const new({required this.onOpenSettings, super.key});

  /// Opens the language and application settings.
  final ValueChanged<BuildContext> onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.app_shell_title),
        actions: [
          IconButton(
            onPressed: () => onOpenSettings(context),
            tooltip: localizations.home_screen_settings_action,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            key: const Key('home-content-constraints'),
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(localizations.home_screen_active_plants(2)),
            ),
          ),
        ),
      ),
    );
  }
}
