import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

export '../economy/wallet.dart'
    show
        InsufficientFunds,
        SpendReason,
        Wallet,
        WalletLedgerDirection,
        WalletLedgerEntry,
        WalletReason,
        WalletTransactionApplied,
        WalletTransactionFailure,
        WalletTransactionRejected,
        WalletTransactionResult;

/// Display appearance selected by the player.
enum AppThemePreference { system, light, dark }

/// Immutable player preferences persisted with the game state.
final class GameSettings {
  /// Creates validated settings.
  new({
    required this.language,
    required this.examsEnabled,
    this.reminderIntervalHours,
    this.ageConfirmedAtUtc,
    this.legalNoticeAcceptedAtUtc,
    this.musicVolume = defaultMusicVolume,
    this.sfxVolume = defaultSfxVolume,
    this.remindersEnabled = false,
    this.themePreference = AppThemePreference.system,
    Map<String, Object?> additionalFields = const {},
  }) : additionalFields = freezeJsonObject(additionalFields) {
    if (!(musicVolume >= 0 && musicVolume <= 1)) {
      throw ArgumentError.value(musicVolume, 'musicVolume');
    }
    if (!(sfxVolume >= 0 && sfxVolume <= 1)) {
      throw ArgumentError.value(sfxVolume, 'sfxVolume');
    }
    if (language != 'de' && language != 'en') {
      throw ArgumentError.value(language, 'language');
    }
    if (reminderIntervalHours != null && reminderIntervalHours! < 1) {
      throw ArgumentError.value(reminderIntervalHours, 'reminderIntervalHours');
    }
  }

  /// Restores settings from their JSON representation.
  factory fromJson(Map<String, Object?> json) {
    final language = json['language'];
    final examsEnabled = json['examsEnabled'];
    final rawReminder = json['reminderIntervalHours'];
    final rawAgeConfirmation = json['ageConfirmedAtUtc'];
    final rawLegalNotice = json['legalNoticeAcceptedAtUtc'];
    if (language is! String || (language != 'de' && language != 'en')) {
      throw const FormatException('Invalid settings.language value.');
    }
    if (examsEnabled is! bool) {
      throw const FormatException('Invalid settings.examsEnabled value.');
    }
    if (rawReminder != null && rawReminder is! int) {
      throw const FormatException(
        'Invalid settings.reminderIntervalHours value.',
      );
    }
    if (rawAgeConfirmation != null && rawAgeConfirmation is! String) {
      throw const FormatException('Invalid settings.ageConfirmedAtUtc value.');
    }
    if (rawLegalNotice != null && rawLegalNotice is! String) {
      throw const FormatException(
        'Invalid settings.legalNoticeAcceptedAtUtc value.',
      );
    }
    if (rawReminder is int && rawReminder < 1) {
      throw const FormatException(
        'Invalid settings.reminderIntervalHours value.',
      );
    }
    final rawMusic = json['musicVolume'];
    final rawSfx = json['sfxVolume'];
    final rawReminders = json['remindersEnabled'];
    final rawThemePreference = json['themePreference'];
    if (rawMusic != null &&
        (rawMusic is! num || rawMusic < 0 || rawMusic > 1)) {
      throw const FormatException('Invalid settings.musicVolume value.');
    }
    if (rawSfx != null && (rawSfx is! num || rawSfx < 0 || rawSfx > 1)) {
      throw const FormatException('Invalid settings.sfxVolume value.');
    }
    if (rawReminders != null && rawReminders is! bool) {
      throw const FormatException('Invalid settings.remindersEnabled value.');
    }
    if (rawThemePreference != null && rawThemePreference is! String) {
      throw const FormatException('Invalid settings.themePreference value.');
    }
    final themePreference = AppThemePreference.values.firstWhere(
      (value) => value.name == rawThemePreference,
      orElse: () => AppThemePreference.system,
    );
    return GameSettings(
      language: language,
      examsEnabled: examsEnabled,
      musicVolume: (rawMusic as num?)?.toDouble() ?? defaultMusicVolume,
      sfxVolume: (rawSfx as num?)?.toDouble() ?? defaultSfxVolume,
      remindersEnabled: rawReminders as bool? ?? false,
      themePreference: themePreference,
      reminderIntervalHours: rawReminder as int?,
      ageConfirmedAtUtc: _readOptionalUtcDate(
        rawAgeConfirmation as String?,
        'ageConfirmedAtUtc',
      ),
      legalNoticeAcceptedAtUtc: _readOptionalUtcDate(
        rawLegalNotice as String?,
        'legalNoticeAcceptedAtUtc',
      ),
      additionalFields: jsonAdditionalFields(json, const {
        'language',
        'examsEnabled',
        'reminderIntervalHours',
        'ageConfirmedAtUtc',
        'legalNoticeAcceptedAtUtc',
        'musicVolume',
        'sfxVolume',
        'remindersEnabled',
        'themePreference',
      }),
    );
  }

  /// Default music volume (0..1).
  static const double defaultMusicVolume = 0.6;

  /// Default sound-effect volume (0..1).
  static const double defaultSfxVolume = 0.8;

  /// Music volume between 0 and 1.
  final double musicVolume;

  /// Sound-effect volume between 0 and 1.
  final double sfxVolume;

  /// Whether the player opted in to local reminder notifications (default off).
  final bool remindersEnabled;

  /// Player-selected app appearance; defaults to the system preference.
  final AppThemePreference themePreference;

  /// Current application language, restricted to supported locales.
  final String language;

  /// Whether course exams are enabled.
  final bool examsEnabled;

  /// Optional player-configured reminder interval in hours.
  final int? reminderIntervalHours;

  /// UTC timestamp of the player's explicit 18+ confirmation, or null.
  /// No birth date or age value is collected or persisted.
  final DateTime? ageConfirmedAtUtc;

  /// UTC timestamp when the player acknowledged the legal learning-game notice.
  final DateTime? legalNoticeAcceptedAtUtc;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with selected settings changed.
  GameSettings copyWith({
    String? language,
    bool? examsEnabled,
    int? reminderIntervalHours,
    bool clearReminderIntervalHours = false,
    DateTime? ageConfirmedAtUtc,
    bool clearAgeConfirmedAtUtc = false,
    DateTime? legalNoticeAcceptedAtUtc,
    bool clearLegalNoticeAcceptedAtUtc = false,
    double? musicVolume,
    double? sfxVolume,
    bool? remindersEnabled,
    AppThemePreference? themePreference,
    Map<String, Object?>? additionalFields,
  }) => GameSettings(
    musicVolume: musicVolume ?? this.musicVolume,
    sfxVolume: sfxVolume ?? this.sfxVolume,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    themePreference: themePreference ?? this.themePreference,
    language: language ?? this.language,
    examsEnabled: examsEnabled ?? this.examsEnabled,
    reminderIntervalHours: clearReminderIntervalHours
        ? null
        : reminderIntervalHours ?? this.reminderIntervalHours,
    ageConfirmedAtUtc: clearAgeConfirmedAtUtc
        ? null
        : ageConfirmedAtUtc ?? this.ageConfirmedAtUtc,
    legalNoticeAcceptedAtUtc: clearLegalNoticeAcceptedAtUtc
        ? null
        : legalNoticeAcceptedAtUtc ?? this.legalNoticeAcceptedAtUtc,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes settings, retaining unrecognized optional metadata.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'language': language,
    'examsEnabled': examsEnabled,
    'reminderIntervalHours': reminderIntervalHours,
    'musicVolume': musicVolume,
    'sfxVolume': sfxVolume,
    'remindersEnabled': remindersEnabled,
    'themePreference': themePreference.name,
    if (ageConfirmedAtUtc != null)
      'ageConfirmedAtUtc': ageConfirmedAtUtc!.toUtc().toIso8601String(),
    if (legalNoticeAcceptedAtUtc != null)
      'legalNoticeAcceptedAtUtc': legalNoticeAcceptedAtUtc!
          .toUtc()
          .toIso8601String(),
  };
}

/// Immutable player identity and appearance choices stored in the save.
final class PlayerState {
  /// Creates a player state.
  new({
    required Map<String, Object?> appearance,
    required this.jobId,
    Map<String, Object?> additionalFields = const {},
  }) : appearance = freezeJsonObject(appearance),
       additionalFields = freezeJsonObject(additionalFields);

  /// Restores player state from its JSON representation.
  factory fromJson(Map<String, Object?> json) {
    final rawJobId = json['jobId'];
    if (rawJobId != null && rawJobId is! String) {
      throw const FormatException('Invalid player.jobId value.');
    }
    return PlayerState(
      appearance: readJsonObject(json['appearance'], 'player.appearance'),
      jobId: rawJobId as String?,
      additionalFields: jsonAdditionalFields(json, const {
        'appearance',
        'jobId',
      }),
    );
  }

  /// Character appearance selections.
  final Map<String, Object?> appearance;

  /// Selected job identifier, or null before a job is chosen.
  final String? jobId;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with selected player fields changed.
  PlayerState copyWith({
    Map<String, Object?>? appearance,
    String? jobId,
    bool clearJobId = false,
    Map<String, Object?>? additionalFields,
  }) => PlayerState(
    appearance: appearance ?? this.appearance,
    jobId: clearJobId ? null : jobId ?? this.jobId,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes the player state.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'appearance': copyJsonObject(appearance),
    'jobId': jobId,
  };
}

/// Immutable course progress and unlocked shop categories.
final class UnlockState {
  /// Creates unlock state.
  new({
    required Map<String, Object?> courseProgress,
    required List<String> categories,
    Map<String, Object?> additionalFields = const {},
  }) : courseProgress = freezeJsonObject(courseProgress),
       categories = List<String>.unmodifiable(categories),
       additionalFields = freezeJsonObject(additionalFields);

  /// Restores unlock state from its JSON representation.
  factory fromJson(Map<String, Object?> json) => UnlockState(
    courseProgress: readJsonObject(
      json['courseProgress'],
      'unlocks.courseProgress',
    ),
    categories: readJsonStringArray(json['categories'], 'unlocks.categories'),
    additionalFields: jsonAdditionalFields(json, const {
      'courseProgress',
      'categories',
    }),
  );

  /// Per-course completion and examination progress.
  final Map<String, Object?> courseProgress;

  /// Ordered identifiers of unlocked shop categories.
  final List<String> categories;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with updated progress or unlocked categories.
  UnlockState copyWith({
    Map<String, Object?>? courseProgress,
    List<String>? categories,
    Map<String, Object?>? additionalFields,
  }) => UnlockState(
    courseProgress: courseProgress ?? this.courseProgress,
    categories: categories ?? this.categories,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes course progress and unlocked categories.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'courseProgress': copyJsonObject(courseProgress),
    'categories': categories.toList(),
  };
}

/// Immutable tent, equipment and plant-slot configuration.
final class RoomState {
  /// Creates a room state with the legal MVP plant-slot limit.
  new({
    required this.plantSlots,
    required this.tent,
    required this.equipment,
    required this.environment,
    Map<String, Object?> additionalFields = const {},
  }) : additionalFields = freezeJsonObject(additionalFields) {
    if (plantSlots < 0 || plantSlots > 3) {
      throw ArgumentError.value(plantSlots, 'plantSlots');
    }
  }

  /// Restores room state from its JSON representation.
  factory fromJson(Map<String, Object?> json) {
    final plantSlots = json['plantSlots'];
    final rawTent = json['tent'];
    if (plantSlots is! int || plantSlots < 0 || plantSlots > 3) {
      throw const FormatException('Invalid room.plantSlots value.');
    }
    if (rawTent != null && rawTent is! String) {
      throw const FormatException('Invalid room.tent value.');
    }
    return RoomState(
      plantSlots: plantSlots,
      tent: rawTent as String?,
      equipment: EquipmentSetup.fromJson(
        readJsonObject(json['equipment'], 'room.equipment'),
      ),
      environment: RoomEnvironment.fromJson(
        readJsonObject(json['environment'], 'room.environment'),
      ),
      additionalFields: jsonAdditionalFields(json, const {
        'plantSlots',
        'tent',
        'equipment',
        'environment',
      }),
    );
  }

  /// Maximum number of plant slots, limited to three in the MVP.
  final int plantSlots;

  /// Installed tent identifier, if one is owned and placed.
  final String? tent;

  /// Equipment installation and placement data.
  final EquipmentSetup equipment;

  /// Baseline temperature and humidity of the player's room.
  final RoomEnvironment environment;

  /// Forward-compatible fields not yet modeled by this app version.
  final Map<String, Object?> additionalFields;

  /// Returns a copy with selected room fields changed.
  RoomState copyWith({
    int? plantSlots,
    String? tent,
    bool clearTent = false,
    EquipmentSetup? equipment,
    RoomEnvironment? environment,
    Map<String, Object?>? additionalFields,
  }) => RoomState(
    plantSlots: plantSlots ?? this.plantSlots,
    tent: clearTent ? null : tent ?? this.tent,
    equipment: equipment ?? this.equipment,
    environment: environment ?? this.environment,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes the room configuration.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'plantSlots': plantSlots,
    'tent': tent,
    'equipment': equipment.toJson(),
    'environment': environment.toJson(),
  };
}

DateTime? _readOptionalUtcDate(String? value, String field) {
  if (value == null) return null;
  try {
    return DateTime.parse(value).toUtc();
  } on FormatException {
    throw FormatException('Invalid settings.$field timestamp.');
  }
}
