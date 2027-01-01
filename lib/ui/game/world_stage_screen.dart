import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/game/world_scene_stages.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/game/first_grow_checklist.dart';
import 'package:growcrafter_academy/ui/comic/comic_speech_bubble.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Calibrated S03 door hit areas in normalized 16:9 coordinates.
const Rect s03BedroomDoorBounds = Rect.fromLTRB(0.863, 0.210, 0.955, 0.895);
const Rect s03BalconyDoorBounds = Rect.fromLTRB(0.125, 0.245, 0.402, 0.790);

/// Resolves only scene/material pairs backed by the current audio specification.
AudioCue? footstepCueForScene(SceneId scene) => switch (scene) {
  // The only confirmed wooden route is the Growshop staircase.
  SceneId.s01Growshop => AudioCue.footstepWood,
  // Concrete is limited to confirmed outdoor street surfaces.
  SceneId.s05Stadtstrasse01 ||
  SceneId.s06Stadtstrasse02 => AudioCue.footstepConcrete,
  _ => null,
};

/// Localized copy passed from the app layer so this screen has no hard-coded UI text.
final class WorldStageLabels {
  /// Creates the labels required by the scene HUD and world hotspots.
  const WorldStageLabels({
    required this.scenes,
    required this.mapShortcut,
    required this.coins,
    required this.time,
    required this.backpack,
    required this.phone,
    required this.settings,
    required this.tablet,
    required this.notebook,
    required this.bedroomDoor,
    required this.apartmentDoor,
    required this.startShift,
    required this.disposeSurplus,
    required this.navigationTitle,
    required this.back,
    required this.character,
    required this.livingRoom,
    required this.jobWarehouse,
    required this.disposalStation,
    required this.assetFallback,
    this.weather = 'Weather',
    this.tentEntry = 'Open grow room',
    this.bedroomBack = 'Back',
    this.firstGrowTitle = 'Guided first grow',
    this.firstGrowSteps = const [
      'Buy seeds',
      'Open the grow tent',
      'Start a plant',
      'Perform first care',
      'Start an Academy course',
    ],
    this.firstGrowHide = 'Hide',
  });

  /// Localized title by scene identifier.
  final Map<SceneId, String> scenes;

  /// Map-shortcut label.
  final String mapShortcut;

  /// Coin-balance label.
  final String coins;

  /// Simulation-time label.
  final String time;

  /// Backpack label.
  final String backpack;

  /// GrowLink phone label.
  final String phone;

  /// Settings label.
  final String settings;

  /// Academy tablet label.
  final String tablet;

  /// Journal notebook label.
  final String notebook;

  /// Bedroom-door label.
  final String bedroomDoor;

  /// Apartment-exit label.
  final String apartmentDoor;

  /// Warehouse shift-action label.
  final String startShift;

  /// Surplus-disposal action label.
  final String disposeSurplus;

  /// Destination-picker heading.
  final String navigationTitle;

  /// Back action label.
  final String back;

  /// Player-character semantics label.
  final String character;

  /// Living-room title.
  final String livingRoom;

  /// Warehouse title.
  final String jobWarehouse;

  /// Disposal-station title.
  final String disposalStation;

  /// Fallback-art notice.
  final String assetFallback;

  /// Weather control label.
  final String weather;

  /// Label for entering the grow tent from the bedroom scene.
  final String tentEntry;

  /// Label for returning from the bedroom scene to the living room.
  final String bedroomBack;
  final String firstGrowTitle;
  final List<String> firstGrowSteps;
  final String firstGrowHide;
}

/// Full-screen 16:9 home world with tap-to-walk and a compact diegetic HUD.
class WorldStageScreen extends StatefulWidget {
  /// Creates a world stage for [scene] with the current game HUD snapshot.
  const WorldStageScreen({
    required this.registry,
    required this.scene,
    required this.coins,
    required this.nowUtc,
    required this.speedLabel,
    required this.labels,
    required this.onNavigate,
    required this.onOpenAcademy,
    this.onOpenJournal,
    required this.onOpenBackpack,
    required this.onOpenGrowLink,
    required this.onOpenSettings,
    this.onOpenCharacterDesigner,
    this.onOpenMap,
    this.onStartShift,
    this.onDisposeSurplus,
    this.onOpenGrowRoom,
    this.onPlayAudio,
    this.canDisposeSurplus = false,
    this.shiftStatusLabel,
    this.isRaining = false,
    this.onToggleRain,
    this.firstGrowCompleted = const [false, false, false, false, false],
    this.onFirstGrowToggle,
    this.onFirstGrowHide,
    this.showFirstGrowChecklist = true,
    super.key,
  });

  /// Approved runtime art lookup.
  final AssetRegistry registry;

  /// Currently active scene.
  final SceneId scene;

  /// Current coin balance.
  final int coins;

  /// Current simulation instant.
  final DateTime nowUtc;

  /// Localized simulation speed label.
  final String speedLabel;

  /// Localized labels for HUD and scene interactions.
  final WorldStageLabels labels;

  /// Navigates to a selected destination.
  final ValueChanged<SceneId> onNavigate;

  /// Opens the Academy tablet.
  final VoidCallback onOpenAcademy;

  /// Legacy optional callback retained for existing tests; journal UI removed.
  final VoidCallback? onOpenJournal;

  /// Opens the backpack.
  final VoidCallback onOpenBackpack;

  /// Opens the GrowLink phone.
  final VoidCallback onOpenGrowLink;

  /// Opens settings.
  final VoidCallback onOpenSettings;

  /// Opens the character designer.
  final VoidCallback? onOpenCharacterDesigner;

  /// Opens the dedicated city-map navigation screen.
  final VoidCallback? onOpenMap;

  /// Starts or resumes the warehouse shift.
  final VoidCallback? onStartShift;

  /// Performs the approved disposal action.
  final VoidCallback? onDisposeSurplus;

  /// Opens the interactive grow-room screen.
  final VoidCallback? onOpenGrowRoom;

  /// Plays an audio cue for movement and world interactions.
  final ValueChanged<AudioCue>? onPlayAudio;

  /// Must only be true when the legal dry-weight total exceeds 50 g.
  final bool canDisposeSurplus;

  /// Localized warehouse shift status, when applicable.
  final String? shiftStatusLabel;

  /// Whether supported city scenes currently use the rain state.
  final bool isRaining;

  /// Toggles the shared world weather state.
  final VoidCallback? onToggleRain;
  final List<bool> firstGrowCompleted;
  final ValueChanged<int>? onFirstGrowToggle;
  final VoidCallback? onFirstGrowHide;
  final bool showFirstGrowChecklist;

  @override
  State<WorldStageScreen> createState() => _WorldStageScreenState();
}

class _WorldStageScreenState extends State<WorldStageScreen> {
  late SceneInspectorController _inspectorController;
  bool _checklistExpanded = false;

  void _onInspectorChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _inspectorController = SceneInspectorController(
      sceneId: widget.scene.folderName,
    )..addListener(_onInspectorChanged);
  }

  @override
  void didUpdateWidget(covariant WorldStageScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _inspectorController
        ..removeListener(_onInspectorChanged)
        ..dispose();
      _inspectorController = SceneInspectorController(
        sceneId: widget.scene.folderName,
      )..addListener(_onInspectorChanged);
    }
  }

  @override
  void dispose() {
    _inspectorController
      ..removeListener(_onInspectorChanged)
      ..dispose();
    super.dispose();
  }

  List<WalkerHotspot> _hotspots() => switch (widget.scene) {
    SceneId.s03Wohnzimmer => [
      WalkerHotspot(
        id: 'tablet-academy',
        bounds: const Rect.fromLTWH(0.47, 0.58, 0.18, 0.22),
        destination: const Offset(0.56, 0.88),
        label: widget.labels.tablet,
        onArrive: widget.onOpenAcademy,
        speechBubble: ComicSpeechBubble(child: Text(widget.labels.tablet)),
      ),
      WalkerHotspot(
        id: 'bedroom-door',
        bounds: s03BedroomDoorBounds,
        destination: const Offset(0.83, 0.87),
        label: widget.labels.bedroomDoor,
        onArrive: () => widget.onNavigate(SceneId.s04SchlafzimmerGrowzelt),
        speechBubble: ComicSpeechBubble(child: Text(widget.labels.bedroomDoor)),
      ),
      WalkerHotspot(
        id: 'balcony-door',
        bounds: const Rect.fromLTWH(0.16, 0.22, 0.24, 0.56),
        destination: const Offset(0.28, 0.87),
        label: 'Balkon — noch gesperrt',
        onArrive: () {},
        speechBubble: ComicSpeechBubble(
          // l10n-ignore: locked balcony notice pending ARB key extraction.
          child: const Text('Der Balkon ist noch nicht verfügbar.'),
        ),
      ),
      WalkerHotspot(
        id: 'apartment-door',
        bounds: const Rect.fromLTWH(0.02, 0.24, 0.14, 0.62),
        destination: const Offset(0.10, 0.88),
        label: widget.labels.apartmentDoor,
        onArrive: _showMap,
      ),
    ],
    SceneId.s04SchlafzimmerGrowzelt => [
      WalkerHotspot(
        id: 'tent-entry',
        bounds: const Rect.fromLTWH(0.32, 0.18, 0.36, 0.52),
        destination: const Offset(0.45, 0.88),
        label: widget.labels.tentEntry,
        onArrive: () => widget.onOpenGrowRoom?.call(),
        speechBubble: ComicSpeechBubble(child: Text(widget.labels.tentEntry)),
      ),
      WalkerHotspot(
        id: 'bedroom-back',
        bounds: const Rect.fromLTWH(0.02, 0.22, 0.16, 0.60),
        destination: const Offset(0.10, 0.88),
        label: widget.labels.bedroomBack,
        onArrive: () => widget.onNavigate(SceneId.s03Wohnzimmer),
      ),
    ],
    SceneId.s09JobLager => [
      WalkerHotspot(
        id: 'start-shift',
        bounds: const Rect.fromLTWH(0.36, 0.28, 0.28, 0.42),
        destination: const Offset(0.50, 0.88),
        label: widget.labels.startShift,
        onArrive: () => widget.onStartShift?.call(),
      ),
    ],
    SceneId.s10Entsorgung
        when widget.canDisposeSurplus && widget.onDisposeSurplus != null =>
      [
        WalkerHotspot(
          id: 'dispose-surplus',
          bounds: const Rect.fromLTWH(0.35, 0.30, 0.30, 0.42),
          destination: const Offset(0.50, 0.88),
          label: widget.labels.disposeSurplus,
          onArrive: widget.onDisposeSurplus!,
        ),
      ],
    _ => const [],
  };

  Future<void> _showMap() async {
    final openMap = widget.onOpenMap;
    if (openMap != null) {
      openMap();
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.labels.navigationTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final scene in [
                SceneId.s01Growshop,
                SceneId.s02Seedshop,
                SceneId.s09JobLager,
                SceneId.s10Entsorgung,
              ])
                ListTile(
                  key: ValueKey<String>('world-map-${scene.name}'),
                  title: Text(widget.labels.scenes[scene] ?? scene.folderName),
                  leading: const Icon(Icons.place_outlined),
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onNavigate(scene);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String get _timeLabel {
    final local = widget.nowUtc.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sceneLabels = WorldSceneLabels(
      livingRoom: widget.labels.livingRoom,
      jobWarehouse: widget.labels.jobWarehouse,
      disposalStation: widget.labels.disposalStation,
      assetFallback: widget.labels.assetFallback,
      tablet: widget.labels.tablet,
      notebook: widget.labels.notebook,
      bedroomDoor: widget.labels.bedroomDoor,
      apartmentDoor: widget.labels.apartmentDoor,
      startShift: widget.labels.startShift,
      disposeSurplus: widget.labels.disposeSurplus,
      sceneTitle: widget.labels.scenes[widget.scene] ?? widget.scene.folderName,
    );
    final effectiveHour =
        _inspectorController.hourOverride ?? widget.nowUtc.toLocal().hour;
    final effectiveRaining =
        widget.isRaining || _inspectorController.weatherIndex == 1;
    final stage = WorldSceneStages(
      registry: widget.registry,
      scene: widget.scene,
      hourOfDay: effectiveHour,
      isRaining: effectiveRaining,
      labels: sceneLabels,
    );
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: SceneViewport.aspectRatio,
                child: WalkerCharacter(
                  key: ValueKey<SceneId>(widget.scene),
                  characterLabel: widget.labels.character,
                  walkablePolygon: widget.scene == SceneId.s03Wohnzimmer
                      ? const [
                          Offset(0.06, 0.80),
                          Offset(0.94, 0.80),
                          Offset(0.98, 0.96),
                          Offset(0.02, 0.96),
                        ]
                      : const [
                          Offset(0.03, 0.66),
                          Offset(0.97, 0.66),
                          Offset(1, 0.98),
                          Offset(0, 0.98),
                        ],
                  onFootstep: widget.onPlayAudio == null
                      ? null
                      : () {
                          final cue = footstepCueForScene(widget.scene);
                          if (cue != null) widget.onPlayAudio!(cue);
                        },
                  foreground: WorldSceneForeground(
                    registry: widget.registry,
                    scene: widget.scene,
                    isRaining: effectiveRaining,
                  ),
                  hotspots: _hotspots(),
                  child: stage,
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ComicPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.labels.scenes[widget.scene] ??
                                widget.scene.folderName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 14),
                          // l10n-ignore: Formatted HUD label combining localized prefix and runtime value
                          Text(
                            '${widget.labels.coins}: ${widget.coins}',
                            key: const Key('world-hud-coins'),
                          ),
                          const SizedBox(width: 14),
                          // l10n-ignore: Formatted HUD label combining localized prefix and runtime value
                          Text(
                            '${widget.labels.time}: $_timeLabel · ${widget.speedLabel}',
                            key: const Key('world-hud-time'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if ((widget.scene == SceneId.s05Stadtstrasse01 ||
                            widget.scene == SceneId.s06Stadtstrasse02) &&
                        widget.onToggleRain != null) ...[
                      _hudButton(
                        'world-hud-weather',
                        widget.isRaining
                            ? Icons.water_drop_outlined
                            : Icons.cloud_outlined,
                        widget.labels.weather,
                        widget.onToggleRain!,
                      ),
                      const SizedBox(width: 8),
                    ],
                    _hudButton(
                      'world-hud-map',
                      Icons.map_outlined,
                      widget.labels.mapShortcut,
                      _showMap,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showFirstGrowChecklist &&
                widget.onFirstGrowToggle != null &&
                widget.onFirstGrowHide != null)
              Positioned(
                right: 10,
                top: 68,
                child: _checklistExpanded
                    ? SizedBox(
                        width: 260,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            FirstGrowChecklist(
                              title: widget.labels.firstGrowTitle,
                              steps: widget.labels.firstGrowSteps,
                              completed: widget.firstGrowCompleted,
                              hideLabel: widget.labels.firstGrowHide,
                              onToggle: widget.onFirstGrowToggle!,
                              onHide: () =>
                                  setState(() => _checklistExpanded = false),
                            ),
                          ],
                        ),
                      )
                    : ActionChip(
                        key: const Key('first-grow-expand-chip'),
                        avatar: const Icon(Icons.checklist, size: 16),
                        // l10n-ignore: Compact checklist chip combining title and count
                        label: Text(
                          '${widget.labels.firstGrowTitle} '
                          '(${widget.firstGrowCompleted.where((v) => v).length}/'
                          '${widget.firstGrowCompleted.length})',
                        ),
                        onPressed: () =>
                            setState(() => _checklistExpanded = true),
                      ),
              ),
            if (widget.scene == SceneId.s09JobLager &&
                widget.shiftStatusLabel != null)
              Positioned(
                left: 10,
                top: 76,
                child: ComicPanel(child: Text(widget.shiftStatusLabel!)),
              ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _hudButton(
                    'world-hud-backpack',
                    Icons.backpack_outlined,
                    widget.labels.backpack,
                    widget.onOpenBackpack,
                  ),
                  const SizedBox(width: 8),
                  _hudButton(
                    'world-hud-growlink',
                    Icons.phone_iphone_outlined,
                    widget.labels.phone,
                    widget.onOpenGrowLink,
                  ),
                  const SizedBox(width: 8),
                  if (widget.onOpenCharacterDesigner != null) ...[
                    _hudButton(
                      'world-hud-character-designer',
                      Icons.face_outlined,
                      'Charakter anpassen',
                      widget.onOpenCharacterDesigner!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  _hudButton(
                    'world-hud-settings',
                    Icons.settings_outlined,
                    widget.labels.settings,
                    widget.onOpenSettings,
                  ),
                ],
              ),
            ),
            SceneInspectorDrawer(
              controller: _inspectorController,
              showDoorControl: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _hudButton(
    String key,
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) => Tooltip(
    message: label,
    child: SizedBox(
      width: 52,
      height: 52,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key(key),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: ComicPanel(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ),
    ),
  );
}
