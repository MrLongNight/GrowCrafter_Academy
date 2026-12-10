import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/app_lifecycle_service.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget and runtime locale owner for GrowCrafter Academy.
class MyApp extends ConsumerStatefulWidget {
  /// Creates the root application widget.
  const new({super.key, this.enableLifecycle = true});

  /// Whether this app instance should attach its runtime lifecycle services.
  final bool enableLifecycle;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final ValueNotifier<Locale?> _selectedLocale = ValueNotifier(null);
  final ValueNotifier<bool> _examsEnabled = ValueNotifier(true);
  bool _hasPendingExamPreference = false;
  AppLifecycleService? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (widget.enableLifecycle) unawaited(_initializeLifecycle());
  }

  Future<void> _initializeLifecycle() async {
    final source = await rootBundle.loadString('assets/data/strains.json');
    if (!mounted) return;
    final catalog = StrainCatalog.fromJsonString(source);
    final engine = SimulationEngine(
      strains: Map.unmodifiable({
        for (final strain in catalog.availableForMvp) strain.id: strain,
      }),
    );
    final session = ref.read(gameSessionProvider.notifier);
    final clock = ref.read(clockProvider);
    final ticker = ForegroundTicker(
      session: session,
      clock: clock,
      engine: engine,
    );
    final lifecycle = AppLifecycleService(
      session: session,
      clock: clock,
      ticker: ticker,
      engine: engine,
    )..attach();
    _lifecycle = lifecycle;
    await lifecycle.resume();
    if (!mounted) return;
    final loadedState = session.currentState;
    if (loadedState != null) {
      if (_hasPendingExamPreference) {
        session.currentState = loadedState.copyWith(
          settings: loadedState.settings.copyWith(
            examsEnabled: _examsEnabled.value,
          ),
        );
        session.scheduleSave();
      } else {
        _examsEnabled.value = loadedState.settings.examsEnabled;
      }
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _selectedLocale.dispose();
    _examsEnabled.dispose();
    super.dispose();
  }

  Future<void> _openGrowRoom(BuildContext context) async {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GrowRoomScreen()),
    );
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
  }

  void _updateExamsEnabled(bool enabled) {
    _examsEnabled.value = enabled;
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) {
      _hasPendingExamPreference = true;
      return;
    }
    session.currentState = current.copyWith(
      settings: current.settings.copyWith(examsEnabled: enabled),
    );
    session.scheduleSave();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: _selectedLocale,
      builder: (context, locale, _) {
        return MaterialApp(
          locale: locale,
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)!.app_shell_title,
          localizationsDelegates: const [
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
            onOpenGame: (context) => unawaited(_openGrowRoom(context)),
            onOpenSettings: (context) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    selectedLocale: _selectedLocale,
                    examsEnabled: _examsEnabled,
                    onLocaleChanged: (locale) {
                      _selectedLocale.value = locale;
                    },
                    onExamsEnabledChanged: _updateExamsEnabled,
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

Locale _resolveLocale(Locale? systemLocale, Iterable<Locale> supportedLocales) {
  if (systemLocale != null) {
    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == systemLocale.languageCode) {
        return supportedLocale;
      }
    }
  }

  return const Locale('de');
}
