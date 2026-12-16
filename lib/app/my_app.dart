import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/app_lifecycle_service.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/events/death_report_dialog.dart';
import 'package:growcrafter_academy/ui/events/game_event_mapper.dart';
import 'package:growcrafter_academy/ui/events/offline_summary_dialog.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/harvest/harvest_screen.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/menu/intro_screen.dart';
import 'package:growcrafter_academy/ui/menu/main_menu_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/age_gate_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/legal_notice_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:growcrafter_academy/ui/shell/academy_shell_screen.dart';
import 'package:growcrafter_academy/ui/shop/shop_screen.dart';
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
    this.currentJob,
    this.utcOffsetFor,
  });

  /// Whether this app instance should attach its runtime lifecycle services.
  final bool enableLifecycle;

  /// Whether the app starts on the main menu instead of the dashboard.
  final bool showMainMenu;

  /// Whether the intro sequence is shown before the main menu.
  final bool enableIntro;

  /// Optional job definition override for deterministic testing.
  final JobDef? currentJob;

  /// Optional local UTC offset resolver for deterministic testing.
  final Duration Function(DateTime utcInstant)? utcOffsetFor;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

enum _AppRoute { dashboard, settings, growRoom, shop, harvest }

const _characterPresetIds = <String>{
  'plant_lover',
  'technician',
  'urban_grower',
};

class _MyAppState extends ConsumerState<MyApp> {
  final ValueNotifier<Locale?> _selectedLocale = ValueNotifier(null);
  final ValueNotifier<bool> _examsEnabled = ValueNotifier(true);
  final ValueNotifier<SpeedFactor> _timeFactor = ValueNotifier(SpeedFactor.x1);
  bool _hasPendingLocalePreference = false;
  bool _hasPendingExamPreference = false;
  bool _hasPendingTimeFactorPreference = false;
  bool _sessionReady = false;
  bool _showAgeGate = false;
  bool _showLegalNotice = false;
  bool _showCharacterSelection = false;
  bool _showIntro = false;
  AppLifecycleService? _lifecycle;
  final List<_AppRoute> _routes = [];
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final List<GameEvent> _pendingUiEvents = [];
  bool _presentingUiEvents = false;

  late final JobDef _effectiveJob =
      widget.currentJob ??
      JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      );

  Duration Function(DateTime utcInstant) get _effectiveUtcOffsetFor =>
      widget.utcOffsetFor ?? _systemUtcOffsetFor;

  static Duration _systemUtcOffsetFor(DateTime utcInstant) =>
      utcInstant.toUtc().toLocal().timeZoneOffset;

  @override
  void initState() {
    super.initState();
    _sessionReady = !widget.enableLifecycle;
    _showIntro =
        widget.showMainMenu && widget.enableIntro && !widget.enableLifecycle;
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
      onEvent: _queueGameEvent,
      currentJob: _effectiveJob,
      utcOffsetFor: _effectiveUtcOffsetFor,
    );
    final lifecycle = AppLifecycleService(
      session: session,
      clock: clock,
      ticker: ticker,
      engine: engine,
      onEvent: _queueGameEvent,
      currentJob: _effectiveJob,
      utcOffsetFor: _effectiveUtcOffsetFor,
    )..attach();
    _lifecycle = lifecycle;
    await lifecycle.resume();
    if (!mounted) return;
    for (final event in session.takeEvents()) {
      _queueGameEvent(event, consumeSessionQueue: false);
    }
    final loadedState = session.currentState;
    if (loadedState != null) {
      if (_hasPendingLocalePreference ||
          _hasPendingExamPreference ||
          _hasPendingTimeFactorPreference) {
        final effectiveLanguage = _hasPendingLocalePreference
            ? _resolvedLanguageCode(_selectedLocale.value)
            : loadedState.settings.language;
        if (!_hasPendingLocalePreference) {
          _selectedLocale.value = Locale(loadedState.settings.language);
        }
        session.currentState = loadedState.copyWith(
          settings: loadedState.settings.copyWith(
            language: effectiveLanguage,
            examsEnabled: _hasPendingExamPreference
                ? _examsEnabled.value
                : loadedState.settings.examsEnabled,
          ),
          time: loadedState.time.copyWith(
            permanentFactor: _hasPendingTimeFactorPreference
                ? _timeFactor.value
                : loadedState.time.permanentFactor,
          ),
        );
        _hasPendingLocalePreference = false;
        _hasPendingExamPreference = false;
        _hasPendingTimeFactorPreference = false;
        session.scheduleSave();
      } else {
        _selectedLocale.value = Locale(loadedState.settings.language);
        _examsEnabled.value = loadedState.settings.examsEnabled;
        _timeFactor.value = loadedState.time.permanentFactor;
      }
    }
    final currentSettings = session.currentState?.settings;
    final ageConfirmed = currentSettings?.ageConfirmedAtUtc != null;
    final legalNoticeAccepted =
        currentSettings?.legalNoticeAcceptedAtUtc != null;
    final currentPlayer = session.currentState?.player;
    final characterSelected = _characterPresetIds.contains(
      currentPlayer?.appearance['characterId'],
    );
    setState(() {
      _sessionReady = true;
      _showAgeGate = !ageConfirmed;
      _showLegalNotice = ageConfirmed && !legalNoticeAccepted;
      _showCharacterSelection =
          ageConfirmed && legalNoticeAccepted && !characterSelected;
      _showIntro =
          ageConfirmed &&
          legalNoticeAccepted &&
          characterSelected &&
          widget.showMainMenu &&
          widget.enableIntro;
    });
    _scheduleUiEventPresentation();
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _selectedLocale.dispose();
    _examsEnabled.dispose();
    _timeFactor.dispose();
    super.dispose();
  }

  void _queueGameEvent(GameEvent event, {bool consumeSessionQueue = true}) {
    if (consumeSessionQueue) {
      ref.read(gameSessionProvider.notifier).takeEvents();
    }
    _pendingUiEvents.add(event);
    _pendingUiEvents.sort(
      (left, right) => _eventPriority(left).compareTo(_eventPriority(right)),
    );
    _scheduleUiEventPresentation();
  }

  int _eventPriority(GameEvent event) => switch (event) {
    OfflineSummary() => 0,
    PlantDied() => 1,
    _ => 2,
  };

  void _scheduleUiEventPresentation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_presentPendingUiEvents());
    });
  }

  Future<void> _presentPendingUiEvents() async {
    if (!mounted ||
        !_sessionReady ||
        _showAgeGate ||
        _showLegalNotice ||
        _showCharacterSelection ||
        _presentingUiEvents) {
      return;
    }
    final navigatorContext = _navigatorKey.currentContext;
    if (navigatorContext == null) return;

    _presentingUiEvents = true;
    try {
      while (_pendingUiEvents.isNotEmpty && mounted) {
        final event = _pendingUiEvents.removeAt(0);
        switch (event) {
          case OfflineSummary():
            await showDialog<void>(
              context: navigatorContext,
              useRootNavigator: false,
              builder: (_) => OfflineSummaryDialog(summary: event),
            );
          case PlantDied():
            final state = ref.read(gameSessionProvider);
            final report = _buildDeathReport(event, state);
            await showDialog<void>(
              context: navigatorContext,
              useRootNavigator: false,
              builder: (dialogContext) => DeathReportDialog(
                report: report,
                onOpenLearningContent: (contentId) =>
                    _openDeathLearningContent(dialogContext, contentId),
                onNewGrow: () => _startNewGrowFromDeath(dialogContext),
              ),
            );
          default:
            final message = localizeGameEvent(
              AppLocalizations.of(navigatorContext)!,
              event,
            );
            ScaffoldMessenger.maybeOf(navigatorContext)
                ?.showSnackBar(SnackBar(content: Text(message)));
            await Future<void>.delayed(const Duration(milliseconds: 250));
        }
      }
    } finally {
      _presentingUiEvents = false;
      if (_pendingUiEvents.isNotEmpty) _scheduleUiEventPresentation();
    }
  }

  DeathReport _buildDeathReport(PlantDied event, GameState? state) {
    final currentTimeSeconds = state == null
        ? 0
        : SimClock.fromState(state.sim).simNow.millisecondsSinceEpoch ~/ 1000;
    final timeline = <DeathTimelinePoint>[];
    if (state != null) {
      for (final entry in state.journal) {
        if (entry is! Map<String, Object?> ||
            entry['recordType'] != 'growJournal') {
          continue;
        }
        try {
          final journal = GrowJournal.fromJson(entry);
          timeline.addAll(
            journal.samples.map(
              (sample) => DeathTimelinePoint(
                timeSeconds: sample.timeSeconds,
                moisturePercent: sample.moisturePercent,
                temperatureCelsius: sample.temperatureCelsius,
                humidityPercent: sample.humidityPercent,
                stressPercent: sample.stressPercent,
              ),
            ),
          );
        } on Object {
          // Ignore an invalid optional journal record; the death cause remains.
        }
      }
    }
    return DeathReport.create(
      event: event,
      deathTimeSeconds: event.timeSeconds ?? currentTimeSeconds,
      timeline: timeline,
    );
  }

  void _openDeathLearningContent(BuildContext context, String contentId) {
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          _eventText(
            context,
            'Lerninhalt ' +
                contentId +
                ' wird mit den Kurs-Screens aus M6 angebunden.',
            'Learning content ' +
                contentId +
                ' will be connected with the course screens from M6.',
          ),
        ),
      ),
    );
  }

  void _startNewGrowFromDeath(BuildContext context) {
    Navigator.of(context).pop();
    _startNewGame(context);
  }

  Future<void> _openGrowRoom() async {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    if (!mounted) return;
    _pushRoute(_AppRoute.growRoom);
  }

  Widget _homeScreen() => HomeScreen(
    onOpenGame: (_) => unawaited(_openGrowRoom()),
    onOpenSettings: (_) => _openSettings(),
  );

  Widget _mainMenu() => MainMenuScreen(
    sessionReady: _sessionReady,
    canExit:
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS),
    onContinue: (_) => _openDashboard(),
    onNewGame: _startNewGame,
    onOpenGrowRoom: (_) => unawaited(_openGrowRoom()),
    onOpenSettings: (_) => _openSettings(),
    onExit: () {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        unawaited(SystemNavigator.pop());
      }
    },
  );

  void _pushRoute(_AppRoute route) {
    if (!mounted) return;
    setState(() => _routes.add(route));
  }

  void _openDashboard() => _pushRoute(_AppRoute.dashboard);

  Widget _buildRoute(_AppRoute route) => switch (route) {
    _AppRoute.dashboard => Builder(
      builder: (routeContext) => AcademyShellScreen(
        onReturnToMenu: () => Navigator.of(routeContext).pop(),
        onOpenGame: () => unawaited(_openGrowRoom()),
        onOpenSettings: _openSettings,
        onOpenShop: () => _pushRoute(_AppRoute.shop),
      ),
    ),
    _AppRoute.settings => SettingsScreen(
      selectedLocale: _selectedLocale,
      examsEnabled: _examsEnabled,
      timeFactor: _timeFactor,
      onTimeFactorChanged: _updateTimeFactor,
      onDeleteSave: _deleteSave,
      onLocaleChanged: _updateLocale,
      onExamsEnabledChanged: _updateExamsEnabled,
    ),
    _AppRoute.growRoom => GrowRoomScreen(
      currentJob: _effectiveJob,
      utcOffsetFor: _effectiveUtcOffsetFor,
      onOpenHarvest: () => _pushRoute(_AppRoute.harvest),
    ),
    _AppRoute.harvest => Builder(
      builder: (routeContext) =>
          HarvestScreen(onBack: () => Navigator.of(routeContext).pop()),
    ),
    _AppRoute.shop => Builder(
      builder: (routeContext) =>
          ShopScreen(onBack: () => Navigator.of(routeContext).pop()),
    ),
  };

  void _openSettings() => _pushRoute(_AppRoute.settings);

  void _startNewGame(BuildContext _) {
    final now = ref.read(clockProvider).nowUtc();
    final session = ref.read(gameSessionProvider.notifier);
    final previous = session.currentState;
    var next = GameState.initial(
      nowUtc: now,
      rng: SeededRng(now.microsecondsSinceEpoch),
    );
    if (previous != null) {
      next = next.copyWith(
        player: next.player.copyWith(appearance: previous.player.appearance),
        settings: next.settings.copyWith(
          language: previous.settings.language,
          examsEnabled: previous.settings.examsEnabled,
          reminderIntervalHours: previous.settings.reminderIntervalHours,
          ageConfirmedAtUtc: previous.settings.ageConfirmedAtUtc,
          legalNoticeAcceptedAtUtc: previous.settings.legalNoticeAcceptedAtUtc,
        ),
      );
    }
    _examsEnabled.value = next.settings.examsEnabled;
    _timeFactor.value = next.time.permanentFactor;
    _hasPendingLocalePreference = false;
    _hasPendingExamPreference = false;
    _hasPendingTimeFactorPreference = false;
    session
      ..currentState = next
      ..scheduleSave();
    _openDashboard();
  }

  void _confirmAge() {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final now = ref.read(clockProvider).nowUtc();
    session.currentState = current.copyWith(
      settings: current.settings.copyWith(ageConfirmedAtUtc: now),
    );
    session.scheduleSave();
    setState(() {
      _showAgeGate = false;
      _showLegalNotice = current.settings.legalNoticeAcceptedAtUtc == null;
      _showCharacterSelection =
          !_showLegalNotice &&
          !_characterPresetIds.contains(
            current.player.appearance['characterId'],
          );
      _showIntro =
          !_showLegalNotice &&
          !_showCharacterSelection &&
          widget.showMainMenu &&
          widget.enableIntro;
    });
    if (!_showLegalNotice) _scheduleUiEventPresentation();
  }

  void _acceptLegalNotice() {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final now = ref.read(clockProvider).nowUtc();
    session.currentState = current.copyWith(
      settings: current.settings.copyWith(
        language:
            _selectedLocale.value?.languageCode ?? current.settings.language,
        legalNoticeAcceptedAtUtc: now,
      ),
    );
    session.scheduleSave();
    setState(() {
      _showLegalNotice = false;
      _showCharacterSelection = true;
      _showIntro = false;
    });
    _scheduleUiEventPresentation();
  }

  void _completeCharacterSelection(Map<String, Object?> appearance) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null ||
        !_characterPresetIds.contains(appearance['characterId'])) {
      return;
    }
    session.currentState = current.copyWith(
      player: current.player.copyWith(appearance: appearance),
    );
    session.scheduleSave();
    setState(() {
      _showCharacterSelection = false;
      _showIntro = widget.showMainMenu && widget.enableIntro;
    });
    _scheduleUiEventPresentation();
  }

  void _completeIntro() {
    if (!mounted || !_showIntro) return;
    setState(() => _showIntro = false);
  }

  String _resolvedLanguageCode(Locale? locale) => _resolveLocale(
    locale ??
        WidgetsBinding.instance.platformDispatcher.locales.firstOrNull ??
        WidgetsBinding.instance.platformDispatcher.locale,
    AppLocalizations.supportedLocales,
  ).languageCode;

  void _updateLocale(Locale? locale) {
    _selectedLocale.value = locale;
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) {
      _hasPendingLocalePreference = true;
      return;
    }
    session
      ..currentState = current.copyWith(
        settings: current.settings.copyWith(
          language: _resolvedLanguageCode(locale),
        ),
      )
      ..scheduleSave();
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

  Future<void> _deleteSave() async {
    final session = ref.read(gameSessionProvider.notifier);
    await session.deleteSave();
    if (!mounted) return;
    final now = ref.read(clockProvider).nowUtc();
    session.currentState = GameState.initial(
      nowUtc: now,
      rng: SeededRng(now.microsecondsSinceEpoch),
    );
    _selectedLocale.value = null;
    _examsEnabled.value = true;
    _timeFactor.value = SpeedFactor.x1;
    _hasPendingLocalePreference = false;
    _hasPendingExamPreference = false;
    _hasPendingTimeFactorPreference = false;
    setState(() {
      _routes.clear();
      _showAgeGate = true;
      _showLegalNotice = false;
      _showCharacterSelection = false;
      _showIntro = false;
    });
  }

  void _updateTimeFactor(SpeedFactor factor) {
    _timeFactor.value = factor;
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) {
      _hasPendingTimeFactorPreference = true;
      return;
    }
    session.currentState = current.copyWith(
      time: current.time.copyWith(permanentFactor: factor),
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
          home: NavigatorPopHandler(
            enabled: _routes.isNotEmpty,
            onPop: () => _navigatorKey.currentState?.pop(),
            child: Navigator(
              key: _navigatorKey,
              pages: [
                MaterialPage<void>(
                  name: _showAgeGate
                      ? '/age-gate'
                      : _showLegalNotice
                      ? '/legal-notice'
                      : _showCharacterSelection
                      ? '/character-selection'
                      : _showIntro
                      ? '/intro'
                      : widget.showMainMenu
                      ? '/menu'
                      : '/home',
                  key: ValueKey<String>(
                    _showAgeGate
                        ? 'age-gate'
                        : _showLegalNotice
                        ? 'legal-notice'
                        : _showCharacterSelection
                        ? 'character-selection'
                        : _showIntro
                        ? 'intro'
                        : widget.showMainMenu
                        ? 'main-menu'
                        : 'home',
                  ),
                  child: widget.enableLifecycle && !_sessionReady
                      ? const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        )
                      : _showAgeGate
                      ? AgeGateScreen(onConfirm: _confirmAge)
                      : _showLegalNotice
                      ? LegalNoticeScreen(
                          onAccept: _acceptLegalNotice,
                          selectedLocale: _selectedLocale,
                        )
                      : _showCharacterSelection
                      ? CharacterSelectionScreen(
                          initialAppearance:
                              ref
                                  .read(gameSessionProvider)
                                  ?.player
                                  .appearance ??
                              const <String, Object?>{},
                          onComplete: _completeCharacterSelection,
                        )
                      : widget.showMainMenu
                      ? (_showIntro
                            ? IntroScreen(onComplete: _completeIntro)
                            : _mainMenu())
                      : _homeScreen(),
                ),
                for (var index = 0; index < _routes.length; index++)
                  MaterialPage<void>(
                    name: switch (_routes[index]) {
                      _AppRoute.dashboard => '/dashboard',
                      _AppRoute.settings => '/settings',
                      _AppRoute.growRoom => '/grow-room',
                      _AppRoute.shop => '/shop',
                      _AppRoute.harvest => '/harvest',
                    },
                    key: ValueKey<String>('${_routes[index].name}-$index'),
                    child: _buildRoute(_routes[index]),
                  ),
              ],
              onDidRemovePage: (_) {
                if (_routes.isEmpty) return;
                final removed = _routes.removeLast();
                if (removed == _AppRoute.growRoom) {
                  unawaited(
                    SystemChrome.setPreferredOrientations(const [
                      DeviceOrientation.landscapeLeft,
                      DeviceOrientation.landscapeRight,
                    ]),
                  );
                }
                setState(() {});
              },
            ),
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

String _eventText(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
