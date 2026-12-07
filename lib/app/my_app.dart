import 'package:material_ui/material_ui.dart';

import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';

/// Root widget and runtime locale owner for GrowCrafter Academy.
class MyApp extends StatefulWidget {
  /// Creates the root application widget.
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<Locale?> _selectedLocale = ValueNotifier(null);

  void _selectLocale(Locale? locale) {
    _selectedLocale.value = locale;
  }

  @override
  void dispose() {
    _selectedLocale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: _selectedLocale,
      builder: (context, locale, _) {
        return MaterialApp(
          locale: locale,
          onGenerateTitle: (context) =>
              AppLocalizations.of(context).app_shell_title,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: _resolveLocale,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF28C28),
            ),
          ),
          home: HomeScreen(
            onOpenSettings: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    selectedLocale: _selectedLocale,
                    onLocaleChanged: _selectLocale,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Locale _resolveLocale(
  Locale? systemLocale,
  Iterable<Locale> supportedLocales,
) {
  if (systemLocale != null) {
    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == systemLocale.languageCode) {
        return supportedLocale;
      }
    }
  }

  return const Locale('de');
}
