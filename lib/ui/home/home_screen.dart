import 'package:material_ui/material_ui.dart';

import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';

/// First screen of the Academy.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({
    required this.onOpenSettings,
    super.key,
  });

  /// Opens the language and application settings.
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.app_shell_title),
        actions: [
          IconButton(
            onPressed: onOpenSettings,
            tooltip: localizations.home_screen_settings_action,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Center(
        child: Text(localizations.home_screen_active_plants(2)),
      ),
    );
  }
}
