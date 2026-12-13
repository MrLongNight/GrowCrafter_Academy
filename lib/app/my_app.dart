import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/app_lifecycle_service.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/menu/intro_screen.dart';
import 'package:growcrafter_academy/ui/menu/main_menu_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:growcrafter_academy/ui/shell/academy_shell_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget and runtime locale owner for GrowCrafter Academy.
class MyApp extends ConsumerStatefulWidget {
  /// Creates the root application widget.
  const new({
    super.key,
    this.enableLifecycle = true,
    this.showMainMenu = true,
    this.enableIntro = true,
  });

  /// Whether this app instance should attach its runtime lifecycle services.
  final bool enableLifecycle;
  final bool showMainMenu;
  final bool enableIntro;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final ValueNotifier<Locale?> _selectedLocale = ValueNotifier(null);
  final ValueNotifier<bool> _examsEnabled = ValueNotifier(true);
  bool _hasPendingExamPreference = false;
  bool _sessionReady = false;
  bool _showIntro = false;
  AppLifecycleService? _lifecycle;

  @override
  void initState() {
    super.initState();
    _sessionReady = !widget.enableLifecycle;
    _showIntro = widget.showMainMenu && widget.enableIntro;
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
    setState(() => _sessionReady = true);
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
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const GrowRoomScreen()));
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
  }

  Widget _homeScreen() => HomeScreen(
    onOpenGame: (context) => unawaited(_openGrowRoom(context)),
    onOpenSettings: _openSettings,
  );

  Widget _mainMenu() => MainMenuScreen(
    sessionReady: _sessionReady,
    canExit:
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS),
    onContinue: _openDashboard,
    onNewGame: _startNewGame,
    onOpenGrowRoom: (context) => unawaited(_openGrowRoom(context)),
    onOpenSettings: _openSettings,
    onExit: () {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        unawaited(SystemNavigator.pop());
      }
    },
  );

  void _openDashboard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (shellContext) => AcademyShellScreen(
          onReturnToMenu: () => Navigator.of(shellContext).pop(),
          onOpenGame: () => unawaited(_openGrowRoom(shellContext)),
          onOpenSettings: () => _openSettings(shellContext),
        ),
      ),
    );
  }

  void _startNewGame(BuildContext context) {
    final now = ref.read(clockProvider).nowUtc();
    final next = GameState.initial(
      nowUtc: now,
      rng: SeededRng(now.microsecondsSinceEpoch),
    );
    _examsEnabled.value = next.settings.examsEnabled;
    _hasPendingExamPreference = false;
    final session = ref.read(gameSessionProvider.notifier);
    session.currentState = next;
    session.scheduleSave();
    _openDashboard(context);
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          selectedLocale: _selectedLocale,
          examsEnabled: _examsEnabled,
          onLocaleChanged: (locale) => _selectedLocale.value = locale,
          onExamsEnabledChanged: _updateExamsEnabled,
        ),
      ),
    );
  }

  void _completeIntro() {
    if (!mounted || !_showIntro) return;
    setState(() => _showIntro = false);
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
          theme: AcademyTheme.light(),
          home: widget.showMainMenu
              ? (_showIntro
                    ? IntroScreen(onComplete: _completeIntro)
                    : _mainMenu())
              : _homeScreen(),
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
