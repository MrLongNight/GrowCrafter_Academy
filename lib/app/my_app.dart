import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/app_lifecycle_service.dart';
import 'package:growcrafter_academy/app/app_theme_preference_provider.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/foreground_ticker.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/app/orientation_controller.dart';
import 'package:growcrafter_academy/app/reminder_service.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:growcrafter_academy/ui/character/character_designer_screen.dart';
import 'package:growcrafter_academy/ui/debug/debug_menu_screen.dart';
import 'package:growcrafter_academy/ui/events/death_report_dialog.dart';
import 'package:growcrafter_academy/ui/events/game_event_mapper.dart';
import 'package:growcrafter_academy/ui/events/offline_summary_dialog.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/game/city_map_screen.dart';
import 'package:growcrafter_academy/ui/game/scene_transition_screen.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:growcrafter_academy/ui/harvest/harvest_screen.dart';
import 'package:growcrafter_academy/ui/journal/journal_screen.dart';
import 'package:growcrafter_academy/ui/menu/intro_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/age_gate_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:growcrafter_academy/ui/onboarding/legal_notice_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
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
    this.reminderScheduler,
    this.audioBackend,
  });

  /// Optional reminder scheduler override; defaults to local notifications
  /// when the runtime lifecycle is enabled.
  final ReminderScheduler? reminderScheduler;

  /// Optional audio backend override (defaults to `audioplayers` at runtime and
  /// silence in widget tests with `enableLifecycle: false`).
  final AudioBackend? audioBackend;

  /// Whether this app instance should attach its runtime lifecycle services.
  final bool enableLifecycle;

  /// Legacy startup option retained for compatibility; the city map is always the hub.
  @Deprecated('The city map is the application start page.')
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

enum _AppRoute {
  dashboard,
  sceneTransition,
  cityMap,
  settings,
  characterDesigner,
  growRoom,
  growLink,
  backpack,
  shop,
  seedshop,
  harvest,
  academy,
  journal,
  debugMenu,
}

const _characterPresetIds = <String>{
  'mvp_grower',
  'plant_lover',
  'technician',
  'urban_grower',
};

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  final ValueNotifier<Locale?> _selectedLocale = ValueNotifier(null);
  final ValueNotifier<bool> _examsEnabled = ValueNotifier(true);
  final ValueNotifier<bool> _remindersEnabled = ValueNotifier(false);
  final ValueNotifier<int?> _reminderIntervalHours = ValueNotifier(null);
  late final AudioService _audio;
  ReminderController? _reminders;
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
  SimulationEngine? _engine;
  SmartMonitorEvaluator? _smartMonitorEvaluator;
  final Map<SmartTelemetryChannel, DateTime> _smartAlertLastFiredAt = {};
  AcademySkillTree? _skillTree;
  final List<_AppRoute> _routes = [];
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final List<GameEvent> _pendingUiEvents = [];
  bool _presentingUiEvents = false;
  AssetRegistry _assetRegistry = AssetRegistry.empty;
  SceneId _activeWorldScene = SceneId.s03Wohnzimmer;
  SceneId _transitionScene = SceneId.s05Stadtstrasse01;
  SceneId _transitionTarget = SceneId.s03Wohnzimmer;
  bool _isWorldRaining = false;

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
    final currentThemePreference = ref
        .read(gameSessionProvider)
        ?.settings
        .themePreference;
    if (currentThemePreference != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(appThemePreferenceProvider.notifier)
            .setPreference(currentThemePreference);
      });
    }
    WidgetsBinding.instance.addObserver(this);
    unawaited(AppOrientationController().lockLandscapeFullscreen());
    unawaited(_loadWorldAssets());
    _audio = AudioService(
      backend:
          widget.audioBackend ??
          (widget.enableLifecycle
              ? AudioplayersBackend()
              : const SilentAudioBackend()),
      availableAssets: <String>{},
    );
    _sessionReady = !widget.enableLifecycle;
    final scheduler =
        widget.reminderScheduler ??
        (widget.enableLifecycle ? LocalNotificationsScheduler() : null);
    if (scheduler != null) _reminders = ReminderController(scheduler);
    _showIntro = widget.enableIntro && !widget.enableLifecycle;
    if (widget.enableLifecycle) unawaited(_initializeLifecycle());
  }

  Future<void> _loadWorldAssets() async {
    final registry = await AssetRegistry.loadFromBundle();
    if (!mounted) return;
    setState(() => _assetRegistry = registry);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        unawaited(_audio.pauseMusic());
      case AppLifecycleState.resumed:
        unawaited(_audio.resumeMusic());
      case AppLifecycleState.detached:
        unawaited(_audio.stopMusic());
    }
  }

  Future<void> _initializeLifecycle() async {
    final audioAssets = await AudioService.discoverBundledAssets();
    _audio.updateAvailableAssets(audioAssets);
    final source = await rootBundle.loadString(
      'game_assets/runtime/data/strains.json',
    );
    final seedCatalogRaw = await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_catalog.json',
    );
    final seedMappingRaw = await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_strain_mapping.json',
    );
    final skillTreeRaw = await rootBundle.loadString(
      'game_assets/runtime/data/skill_tree.json',
    );
    final monitorCapabilitiesRaw = await rootBundle.loadString(
      'game_assets/runtime/data/smart_monitor_capabilities.json',
    );
    if (!mounted) return;
    final catalog = StrainCatalog.fromJsonString(source);
    final seedCatalog = ProductCatalog.fromJson(
      jsonDecode(seedCatalogRaw) as Map<String, Object?>,
    );
    final seedMapping = SeedshopStrainMapping.fromJson(
      jsonDecode(seedMappingRaw) as Map<String, Object?>,
    );
    _skillTree = AcademySkillTree.fromJson(
      jsonDecode(skillTreeRaw) as Map<String, Object?>,
    );
    _smartMonitorEvaluator = SmartMonitorEvaluator(
      capabilities: SmartMonitorCapabilities.fromJson(
        jsonDecode(monitorCapabilitiesRaw) as Map<String, Object?>,
      ),
    );
    final allStrains = <String, StrainDef>{
      for (final strain in catalog.availableForMvp) strain.id: strain,
      ...seedMapping.playableStrains(seedCatalog),
    };
    final engine = SimulationEngine(strains: Map.unmodifiable(allStrains));
    _engine = engine;
    final session = ref.read(gameSessionProvider.notifier);
    final clock = ref.read(clockProvider);
    final ticker = ForegroundTicker(
      session: session,
      clock: clock,
      engine: engine,
      onEvent: _queueGameEvent,
      onStateUpdated: _evaluateSmartMonitorState,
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
      ref
          .read(appThemePreferenceProvider.notifier)
          .setPreference(loadedState.settings.themePreference);
      if (_hasPendingLocalePreference ||
          _hasPendingExamPreference ||
          _hasPendingTimeFactorPreference) {
        final effectiveLanguage = _hasPendingLocalePreference
            ? _resolvedLanguageCode(_selectedLocale.value)
            : loadedState.settings.language;
        if (!_hasPendingLocalePreference) {
          _selectedLocale.value = Locale(loadedState.settings.language);
        }
        final updatedState = loadedState.copyWith(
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
        session.currentState = updatedState;
        _hasPendingLocalePreference = false;
        _hasPendingExamPreference = false;
        _hasPendingTimeFactorPreference = false;
        _applyAudioReminderSettings(updatedState.settings);
        _applySmartMonitorReminderSettings(updatedState);
        session.scheduleSave();
      } else {
        _selectedLocale.value = Locale(loadedState.settings.language);
        _examsEnabled.value = loadedState.settings.examsEnabled;
        _timeFactor.value = loadedState.time.permanentFactor;
        _applyAudioReminderSettings(loadedState.settings);
        _applySmartMonitorReminderSettings(loadedState);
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
          widget.enableIntro;
    });
    _scheduleUiEventPresentation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle?.dispose();
    _selectedLocale.dispose();
    _examsEnabled.dispose();
    _remindersEnabled.dispose();
    _reminderIntervalHours.dispose();
    _audio.dispose();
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
    _pushRoute(_AppRoute.academy);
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

  void _pushRoute(_AppRoute route) {
    if (!mounted) return;
    setState(() => _routes.add(route));
  }

  Future<String> _exportSaveJson() async {
    final current = ref.read(gameSessionProvider);
    if (current == null) {
      throw StateError('No active savegame.');
    }
    return const JsonEncoder.withIndent('  ').convert(current.toJson());
  }

  Future<String?> _importSaveJson(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, Object?>) {
        return 'Ungültiges Spielstand-JSON.';
      }
      final restored = GameState.fromJson(decoded);
      final session = ref.read(gameSessionProvider.notifier)
        ..currentState = restored;
      await session.saveImmediately(restored);
      _selectedLocale.value = Locale(restored.settings.language);
      ref
          .read(appThemePreferenceProvider.notifier)
          .setPreference(restored.settings.themePreference);
      _examsEnabled.value = restored.settings.examsEnabled;
      _timeFactor.value = restored.time.permanentFactor;
      _applyAudioReminderSettings(restored.settings);
      _applySmartMonitorReminderSettings(restored);
      return null;
    } on Object catch (error) {
      return 'Import fehlgeschlagen: $error';
    }
  }

  void _debugAdvanceTime(Duration delta) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    final engine = _engine;
    if (current == null || engine == null) return;
    final output = engine.advance(current, delta);
    session
      ..currentState = output.state
      ..scheduleSave();
  }

  void _debugAddCoins(int amount) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final credit = current.wallet.credit(
      amount: amount,
      reason: WalletReason.achievement,
      atUtc: ref.read(clockProvider).nowUtc(),
    );
    if (credit is WalletTransactionApplied) {
      session
        ..currentState = current.copyWith(wallet: credit.wallet)
        ..scheduleSave();
    }
  }

  void _debugUnlockMvpCore() {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    final tree = _skillTree;
    if (current == null || tree == null) return;
    final transition = AcademyProgressService.unlockMvpCoreEntry(
      tree: tree,
      progress: current.academyProgress,
    );
    session
      ..currentState = current.copyWith(academyProgress: transition.progress)
      ..scheduleSave();
  }

  void _debugAdvancePlantStage() {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null || current.plants.isEmpty) return;
    const order = PlantStage.values;
    final nextPlants = current.plants.map((plant) {
      final idx = order.indexOf(plant.stage);
      if (idx < 0 || idx + 1 >= order.length) return plant;
      return plant.copyWith(stage: order[idx + 1]);
    }).toList();
    session
      ..currentState = current.copyWith(plants: nextPlants)
      ..scheduleSave();
  }

  List<bool> _firstGrowCompleted(GameState? game) {
    final raw = game?.progress['firstGrowChecklist'];
    final values = raw is Map ? raw['completed'] : null;
    return List<bool>.generate(
      5,
      (index) => values is List && index < values.length
          ? values[index] == true
          : false,
    );
  }

  bool _firstGrowDismissed(GameState? game) {
    final raw = game?.progress['firstGrowChecklist'];
    return raw is Map && raw['dismissed'] == true;
  }

  void _updateFirstGrowChecklist({int? toggleIndex, bool dismiss = false}) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final progress = Map<String, Object?>.from(current.progress);
    final raw = progress['firstGrowChecklist'];
    final checklist = raw is Map
        ? Map<String, Object?>.from(raw)
        : <String, Object?>{};
    final rawCompleted = checklist['completed'];
    final completed = List<bool>.generate(
      5,
      (index) => rawCompleted is List &&
              index < rawCompleted.length &&
              rawCompleted[index] == true,
    );
    if (toggleIndex != null && toggleIndex >= 0 && toggleIndex < 5) {
      completed[toggleIndex] = !completed[toggleIndex];
    }
    checklist
      ..['completed'] = completed
      ..['dismissed'] = dismiss || checklist['dismissed'] == true;
    progress['firstGrowChecklist'] = checklist;
    session
      ..currentState = current.copyWith(progress: progress)
      ..scheduleSave();
  }

  void _toggleFirstGrowStep(int index) =>
      _updateFirstGrowChecklist(toggleIndex: index);

  void _dismissFirstGrowChecklist() =>
      _updateFirstGrowChecklist(dismiss: true);

  Widget _buildRoute(_AppRoute route) => switch (route) {
    _AppRoute.sceneTransition => SceneTransitionScreen(
      registry: _assetRegistry,
      scene: _transitionScene,
      onComplete: _completeSceneTransition,
    ),
    _AppRoute.dashboard => Builder(
      builder: (routeContext) {
        final l10n = AppLocalizations.of(routeContext)!;
        final game = ref.watch(gameSessionProvider);
        final simNow = game == null
            ? DateTime.now().toUtc()
            : SimClock.fromState(game.sim).simNow;
        return WorldStageScreen(
          registry: _assetRegistry,
          scene: _activeWorldScene,
          coins: game?.wallet.coins ?? 0,
          nowUtc: simNow,
          speedLabel: '${game?.time.permanentFactor.multiplier ?? 1}×',
          labels: WorldStageLabels(
            scenes: {
              SceneId.s01Growshop: l10n.world_scene_growshop,
              SceneId.s02Seedshop: l10n.world_scene_seedshop,
              SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
              SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
              SceneId.s05Stadtstrasse01: l10n.world_scene_residential_street,
              SceneId.s06Stadtstrasse02: l10n.world_scene_shopping_street,
              SceneId.s08Stadtpark: l10n.world_scene_city_park,
              SceneId.s09JobLager: l10n.world_scene_job_warehouse,
              SceneId.s10Entsorgung: l10n.world_scene_disposal_station,
            },
            mapShortcut: l10n.world_hud_map,
            coins: l10n.debug_menu_coins,
            time: l10n.world_hud_time('').replaceAll(': ', ''),
            backpack: l10n.world_hud_backpack,
            phone: l10n.world_hud_phone,
            settings: l10n.world_hud_settings,
            tablet: l10n.world_hud_tablet,
            notebook: l10n.world_hud_notebook,
            bedroomDoor: l10n.world_hud_bedroom_door,
            apartmentDoor: l10n.world_hud_apartment_door,
            startShift: l10n.world_hud_start_shift,
            disposeSurplus: l10n.world_hud_dispose_surplus,
            navigationTitle: l10n.world_hud_navigation_title,
            back: l10n.age_gate_back,
            character: l10n.world_hud_character,
            livingRoom: l10n.world_scene_living_room,
            jobWarehouse: l10n.world_scene_job_warehouse,
            disposalStation: l10n.world_scene_disposal_station,
            assetFallback: l10n.world_hud_asset_fallback,
            weather: l10n.world_hud_weather,
            firstGrowTitle: l10n.academy_nav_learning,
            firstGrowSteps: [
              l10n.dmi_growshop_door_go_to_seed_shop,
              l10n.world_scene_bedroom,
              l10n.grow_room_plant,
              l10n.death_report_watering,
              l10n.academy_nav_learning,
            ],
            firstGrowHide: l10n.age_gate_back,
          ),
          isRaining: _isWorldRaining,
          firstGrowCompleted: _firstGrowCompleted(game),
          showFirstGrowChecklist: !_firstGrowDismissed(game),
          onFirstGrowToggle: _toggleFirstGrowStep,
          onFirstGrowHide: _dismissFirstGrowChecklist,
          onToggleRain: () =>
              setState(() => _isWorldRaining = !_isWorldRaining),
          onOpenMap: () {
            if (_routes.isEmpty || _routes.last != _AppRoute.cityMap) {
              _pushRoute(_AppRoute.cityMap);
            }
          },
          onNavigate: _beginSceneTransition,
          onOpenAcademy: () => _pushRoute(_AppRoute.academy),
          onOpenJournal: () => _pushRoute(_AppRoute.journal),
          onOpenBackpack: () => _pushRoute(_AppRoute.backpack),
          onOpenGrowLink: () => _pushRoute(_AppRoute.growLink),
          onOpenSettings: _openSettings,
          onStartShift: () => unawaited(_openGrowRoom()),
          onDisposeSurplus: () => _pushRoute(_AppRoute.harvest),
          onOpenGrowRoom: () => unawaited(_openGrowRoom()),
          onPlayAudio: _playAudioCue,
          canDisposeSurplus:
              storedDryWeightFromSaveRecords(game?.harvests ?? const []) >
              maximumResidencePossessionGrams,
        );
      },
    ),
    _AppRoute.cityMap => Builder(
      builder: (routeContext) {
        final l10n = AppLocalizations.of(routeContext)!;
        final game = ref.watch(gameSessionProvider);
        final canDisposeSurplus =
            storedDryWeightFromSaveRecords(game?.harvests ?? const []) >
            maximumResidencePossessionGrams;
        final sceneLabels = <SceneId, String>{
          SceneId.s01Growshop: l10n.world_scene_growshop,
          SceneId.s02Seedshop: l10n.world_scene_seedshop,
          SceneId.s03Wohnzimmer: l10n.world_scene_living_room,
          SceneId.s04SchlafzimmerGrowzelt: l10n.world_scene_bedroom,
          SceneId.s07Balkon: l10n.world_scene_balcony,
          SceneId.s08Stadtpark: l10n.world_scene_city_park,
          SceneId.s09JobLager: l10n.world_scene_job_warehouse,
          SceneId.s10Entsorgung: l10n.world_scene_disposal_station,
        };
        final pendingArtwork = l10n.city_map_scene_assets_pending;
        return CityMapScreen(
          sceneLabels: sceneLabels,
          disabledReasons: {
            SceneId.s07Balkon: pendingArtwork,
            SceneId.s09JobLager: pendingArtwork,
            SceneId.s10Entsorgung: canDisposeSurplus
                ? pendingArtwork
                : l10n.city_map_disposal_locked_reason,
          },
          currentScene: _activeWorldScene,
          title: l10n.world_hud_navigation_title,
          backLabel: l10n.age_gate_back,
          onBack: _routes.isNotEmpty && _routes.last == _AppRoute.cityMap
              ? () => _navigatorKey.currentState?.pop()
              : null,
          academyLabel: l10n.academy_ui_academy_mvp_core,
          onOpenAcademy: () => _pushRoute(_AppRoute.academy),
          journalLabel: l10n.world_hud_notebook,
          onOpenJournal: () => _pushRoute(_AppRoute.journal),
          inventoryLabel: l10n.world_hud_backpack,
          onOpenInventory: () => _pushRoute(_AppRoute.backpack),
          growLinkLabel: l10n.world_hud_phone,
          onOpenGrowLink: () => _pushRoute(_AppRoute.growLink),
          workLabel: l10n.world_hud_start_shift,
          onOpenWork: () => unawaited(_openGrowRoom()),
          settingsLabel: l10n.world_hud_settings,
          onOpenSettings: _openSettings,
          characterLabel: l10n.world_hud_character,
          onOpenCharacterDesigner: () =>
              _pushRoute(_AppRoute.characterDesigner),
          onSelect: _beginSceneTransition,
        );
      },
    ),
    _AppRoute.characterDesigner => CharacterDesignerScreen(
      onClose: () => _navigatorKey.currentState?.pop(),
    ),
    _AppRoute.settings => SettingsScreen(
      onOpenCharacterDesigner: () => _pushRoute(_AppRoute.characterDesigner),
      selectedLocale: _selectedLocale,
      playerControlMode: ref.watch(playerControlModeProvider),
      onPlayerControlModeChanged: (mode) =>
          ref.read(playerControlModeProvider.notifier).update(mode),
      themePreference: ref.watch(appThemePreferenceProvider),
      onThemePreferenceChanged: _updateThemePreference,
      examsEnabled: _examsEnabled,
      timeFactor: _timeFactor,
      onTimeFactorChanged: _updateTimeFactor,
      onDeleteSave: _deleteSave,
      onLocaleChanged: _updateLocale,
      onExamsEnabledChanged: _updateExamsEnabled,
      musicVolume: _audio.musicVolume,
      sfxVolume: _audio.sfxVolume,
      onMusicVolumeChanged: _updateMusicVolume,
      onSfxVolumeChanged: _updateSfxVolume,
      remindersEnabled: _remindersEnabled,
      onRemindersEnabledChanged: (on) => unawaited(_updateReminders(on)),
      reminderIntervalHours: _reminderIntervalHours,
      onReminderIntervalHoursChanged: (h) =>
          unawaited(_updateReminderInterval(h)),
      onExportSave: _exportSaveJson,
      onImportSave: _importSaveJson,
      debugMenuEnabled: kDebugMode,
      onOpenDebugMenu: kDebugMode
          ? () => _pushRoute(_AppRoute.debugMenu)
          : null,
    ),
    _AppRoute.growRoom || _AppRoute.growLink => GrowRoomScreen(
      openGrowLinkOnEntry: route == _AppRoute.growLink,
      currentJob: _effectiveJob,
      utcOffsetFor: _effectiveUtcOffsetFor,
      onOpenHarvest: () => _pushRoute(_AppRoute.harvest),
      onPlayAudio: _playAudioCue,
      onEnableSmartAlerts: _enableSmartAlerts,
      onManualReminderChanged: _updateManualReminder,
    ),
    _AppRoute.backpack => Builder(
      builder: (routeContext) => DmiGrowshopScreen(
        initialTab: 1,
        onBack: () => Navigator.of(routeContext).pop(),
        onOpenMap: () => _pushRoute(_AppRoute.cityMap),
        onOpenGrowLink: () => _pushRoute(_AppRoute.growLink),
        onOpenSettings: _openSettings,
        onOpenSeedshop: () => _pushRoute(_AppRoute.seedshop),
        onPlayAudio: _playAudioCue,
      ),
    ),
    _AppRoute.harvest => Builder(
      builder: (routeContext) => HarvestScreen(
        onBack: () => Navigator.of(routeContext).pop(),
        onPlayAudio: _playAudioCue,
      ),
    ),
    _AppRoute.shop => Builder(
      builder: (routeContext) => DmiGrowshopScreen(
        onBack: () => Navigator.of(routeContext).pop(),
        onOpenMap: () => _pushRoute(_AppRoute.cityMap),
        onOpenGrowLink: () => _pushRoute(_AppRoute.growLink),
        onOpenSettings: _openSettings,
        onOpenSeedshop: () => _pushRoute(_AppRoute.seedshop),
        onPlayAudio: _playAudioCue,
      ),
    ),
    _AppRoute.seedshop => Builder(
      builder: (routeContext) => SeedshopScreen(
        onBack: () => Navigator.of(routeContext).pop(),
        onPlayAudio: _playAudioCue,
      ),
    ),
    _AppRoute.academy => Builder(
      builder: (routeContext) => AcademyScreen(
        onBack: () => Navigator.of(routeContext).pop(),
        onPlayAudio: _playAudioCue,
      ),
    ),
    _AppRoute.journal => Builder(
      builder: (routeContext) =>
          JournalScreen(onBack: () => Navigator.of(routeContext).pop()),
    ),
    _AppRoute.debugMenu => DebugMenuScreen(
      state: ref.watch(gameSessionProvider),
      onAdvanceTime: _debugAdvanceTime,
      onAddCoins: _debugAddCoins,
      onUnlockMvpCore: _debugUnlockMvpCore,
      onAdvancePlantStage: _debugAdvancePlantStage,
      onOpenCharacterEditor: _openCharacterSelectionEditor,
    ),
  };

  void _beginSceneTransition(SceneId target) {
    // Street scenes are visual cutaways, never selectable destinations.
    if (target.isTransitionOnly) return;
    final transitionScene =
        target == SceneId.s01Growshop || target == SceneId.s02Seedshop
        ? SceneId.s06Stadtstrasse02
        : SceneId.s05Stadtstrasse01;
    setState(() {
      _transitionTarget = target;
      _transitionScene = transitionScene;
      if (_routes.isNotEmpty && _routes.last == _AppRoute.cityMap) {
        _routes.removeLast();
      }
      _routes.add(_AppRoute.sceneTransition);
    });
  }

  void _completeSceneTransition() {
    if (!mounted ||
        _routes.isEmpty ||
        _routes.last != _AppRoute.sceneTransition)
      return;
    setState(() {
      final target = _transitionTarget;
      _routes.removeLast();
      switch (target) {
        case SceneId.s01Growshop:
          _routes.add(_AppRoute.shop);
          break;
        case SceneId.s02Seedshop:
          _routes.add(_AppRoute.seedshop);
          break;
        default:
          _activeWorldScene = target;
          if (_routes.isEmpty) _routes.add(_AppRoute.dashboard);
      }
    });
  }

  void _playAudioCue(AudioCue cue) => unawaited(_audio.play(cue));

  void _openSettings() => _pushRoute(_AppRoute.settings);

  void _openCharacterSelectionEditor() {
    setState(() {
      if (_routes.isNotEmpty && _routes.last == _AppRoute.debugMenu) {
        _routes.removeLast();
      }
      _showCharacterSelection = true;
      _showIntro = false;
    });
  }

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
          musicVolume: previous.settings.musicVolume,
          sfxVolume: previous.settings.sfxVolume,
          remindersEnabled: previous.settings.remindersEnabled,
          themePreference: previous.settings.themePreference,
        ),
      );
    }
    ref
        .read(appThemePreferenceProvider.notifier)
        .setPreference(next.settings.themePreference);
    _examsEnabled.value = next.settings.examsEnabled;
    _remindersEnabled.value = next.settings.remindersEnabled;
    _reminderIntervalHours.value = next.settings.reminderIntervalHours;
    _timeFactor.value = next.time.permanentFactor;
    _hasPendingLocalePreference = false;
    _hasPendingExamPreference = false;
    _hasPendingTimeFactorPreference = false;
    session
      ..currentState = next
      ..scheduleSave();
    _routes.clear();
    _activeWorldScene = SceneId.s03Wohnzimmer;
    setState(() {});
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
          !_showLegalNotice && !_showCharacterSelection && widget.enableIntro;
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
      _showIntro = widget.enableIntro;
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
    final nextSettings = current.settings.copyWith(
      language: _resolvedLanguageCode(locale),
    );
    session
      ..currentState = current.copyWith(settings: nextSettings)
      ..scheduleSave();
    if (_remindersEnabled.value) {
      unawaited(_refreshReminder(nextSettings));
    }
  }

  void _updateThemePreference(AppThemePreference preference) {
    ref.read(appThemePreferenceProvider.notifier).setPreference(preference);
    _patchSettings(
      (settings) => settings.copyWith(themePreference: preference),
    );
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

  void _patchSettings(GameSettings Function(GameSettings) patch) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    session.currentState = current.copyWith(settings: patch(current.settings));
    session.scheduleSave();
  }

  void _applyAudioReminderSettings(GameSettings settings) {
    _audio.setSfxVolume(settings.sfxVolume);
    unawaited(_audio.setMusicVolume(settings.musicVolume));
    _remindersEnabled.value = settings.remindersEnabled;
    _reminderIntervalHours.value = settings.reminderIntervalHours;
    if (settings.remindersEnabled) unawaited(_refreshReminder(settings));
    final track = _audio.firstAvailableMusicAsset();
    if (track != null &&
        settings.musicVolume > 0 &&
        _audio.currentMusicAsset == null) {
      unawaited(_audio.startMusic(track));
    }
  }

  void _updateMusicVolume(double value) {
    unawaited(_audio.setMusicVolume(value));
    if (value > 0 && _audio.currentMusicAsset == null) {
      final track = _audio.firstAvailableMusicAsset();
      if (track != null) unawaited(_audio.startMusic(track));
    }
    _patchSettings((s) => s.copyWith(musicVolume: value));
  }

  void _updateSfxVolume(double value) {
    _audio.setSfxVolume(value);
    _patchSettings((s) => s.copyWith(sfxVolume: value));
  }

  AppLocalizations _reminderTexts([String? overrideLanguage]) {
    final lang =
        overrideLanguage ??
        ref
            .read(gameSessionProvider.notifier)
            .currentState
            ?.settings
            .language ??
        _resolvedLanguageCode(_selectedLocale.value);
    return lookupAppLocalizations(Locale(lang == 'en' ? 'en' : 'de'));
  }

  Future<void> _refreshReminder(GameSettings settings) async {
    final texts = _reminderTexts(settings.language);
    await _reminders?.refresh(
      intervalHours: settings.reminderIntervalHours,
      title: texts.reminder_notification_title,
      body: texts.reminder_notification_body,
    );
  }

  Future<void> _updateReminders(bool enabled) async {
    final texts = _reminderTexts();
    final interval = ref
        .read(gameSessionProvider.notifier)
        .currentState
        ?.settings
        .reminderIntervalHours;
    final result =
        await _reminders?.setEnabled(
          enabled: enabled,
          intervalHours: interval,
          title: texts.reminder_notification_title,
          body: texts.reminder_notification_body,
        ) ??
        enabled;
    if (!mounted) return;
    _remindersEnabled.value = result;
    _patchSettings((s) => s.copyWith(remindersEnabled: result));
  }

  Future<bool> _enableSmartAlerts() async =>
      await _reminders?.enableSmartAlerts() ?? false;

  void _applySmartMonitorReminderSettings(GameState state) {
    final texts = _reminderTexts(state.settings.language);
    unawaited(
      _reminders?.refreshManualReminder(
        intervalHours: state.smartMonitor.manualCheckReminderHours,
        title: texts.reminder_notification_title,
        body: texts.reminder_notification_body,
      ),
    );
  }

  Future<bool> _updateManualReminder(int? hours) async {
    final texts = _reminderTexts();
    return await _reminders?.setManualReminder(
          intervalHours: hours,
          title: texts.reminder_notification_title,
          body: texts.reminder_notification_body,
        ) ??
        false;
  }

  void _evaluateSmartMonitorState(GameState state) {
    final evaluator = _smartMonitorEvaluator;
    if (evaluator == null || !(_reminders?.smartAlertsEnabled ?? false)) {
      return;
    }
    final rawClimate = state.room.additionalFields['tentClimate'];
    if (rawClimate is! Map) return;
    final TentClimate tentClimate;
    try {
      tentClimate = TentClimate.fromJson(Map<String, Object?>.from(rawClimate));
    } on FormatException {
      return;
    }
    final nowUtc = SimClock.fromState(state.sim).simNow;
    final roomClimate = RoomClimate.at(
      baseline: state.room.environment,
      simTimeUtc: nowUtc,
    );
    final events = evaluator.evaluate(
      nowUtc: nowUtc,
      equipment: state.room.equipment,
      roomClimate: roomClimate,
      tentClimate: tentClimate,
      plants: state.plants,
      config: state.smartMonitor,
      lastFiredAt: _smartAlertLastFiredAt,
    );
    for (final event in events) {
      _smartAlertLastFiredAt[event.channel] = event.occurredAtUtc;
      unawaited(_reminders?.showSmartAlert(event));
    }
  }

  Future<void> _updateReminderInterval(int hours) async {
    _reminderIntervalHours.value = hours;
    _patchSettings((s) => s.copyWith(reminderIntervalHours: hours));
    final updated = ref
        .read(gameSessionProvider.notifier)
        .currentState
        ?.settings;
    if (updated != null && updated.remindersEnabled) {
      await _refreshReminder(updated);
    }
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
    _remindersEnabled.value = false;
    _reminderIntervalHours.value = null;
    unawaited(
      _reminders?.setEnabled(
        enabled: false,
        intervalHours: null,
        title: '',
        body: '',
      ),
    );
    unawaited(
      _reminders?.setManualReminder(intervalHours: null, title: '', body: ''),
    );
    _reminders?.disableSmartAlerts();
    _smartAlertLastFiredAt.clear();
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
    final themePreference = ref.watch(appThemePreferenceProvider);
    final themeMode = switch (themePreference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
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
          darkTheme: AcademyTheme.dark(),
          themeMode: themeMode,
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
                      : '/city-map',
                  key: ValueKey<String>(
                    _showAgeGate
                        ? 'age-gate'
                        : _showLegalNotice
                        ? 'legal-notice'
                        : _showCharacterSelection
                        ? 'character-selection'
                        : _showIntro
                        ? 'intro'
                        : 'city-map',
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
                          onOpenCharacterDesigner: () =>
                              _pushRoute(_AppRoute.characterDesigner),
                        )
                      : _showIntro
                      ? IntroScreen(onComplete: _completeIntro)
                      : _buildRoute(_AppRoute.cityMap),
                ),
                for (var index = 0; index < _routes.length; index++)
                  MaterialPage<void>(
                    name: switch (_routes[index]) {
                      _AppRoute.dashboard => '/world',
                      _AppRoute.sceneTransition => '/scene-transition',
                      _AppRoute.cityMap => '/city-map',
                      _AppRoute.settings => '/settings',
                      _AppRoute.characterDesigner => '/character-designer',
                      _AppRoute.growRoom => '/grow-room',
                      _AppRoute.growLink => '/grow-link',
                      _AppRoute.backpack => '/backpack',
                      _AppRoute.shop => '/shop',
                      _AppRoute.seedshop => '/seedshop',
                      _AppRoute.harvest => '/harvest',
                      _AppRoute.academy => '/academy',
                      _AppRoute.journal => '/journal',
                      _AppRoute.debugMenu => '/debug',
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
