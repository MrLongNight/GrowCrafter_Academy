// dart format off
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';

/// Player movement input strategy.
enum PlayerControlMode {
  /// Only explicit scene hotspots can be activated.
  clickToActionOnly,
  /// Tapping walkable floor moves the character; hotspots remain actionable.
  hybridTap,
  /// Dragging on free floor moves the character with a floating joystick.
  floatingJoystick,
}

/// Body silhouette used by the modular wardrobe.
enum CharacterBodyType {
  /// Masculine base silhouette.
  male,

  /// Feminine base silhouette.
  female,
}

/// Independently replaceable character equipment layers.
enum WardrobeSlot {
  /// Hair mesh.
  hair,
  /// Upper-body clothing.
  top,
  /// Lower-body clothing.
  bottom,
  /// Footwear.
  shoes,
  /// Optional wearable accessory.
  accessory,
  /// Projected chest badge.
  chestBadge,
  /// Graphic applied to the shirt.
  shirtPrint,
}

/// Source of an item's unlock.
enum UnlockType {
  /// Included in the starter wardrobe.
  freeBasic,
  /// Granted by completing a course.
  courseReward,
  /// Granted by reaching a skill milestone.
  skillMilestone,
  /// Included in a paid content pack.
  iapPack,
}

/// Requirement metadata attached to a wardrobe item.
class UnlockRequirement {
  const UnlockRequirement({
    required this.type,
    this.requiredCourseOrSkillId,
    this.iapPackId,
    this.displayPriceLabel,
  });

  /// Unlock source category.
  final UnlockType type;
  /// Course or skill-tree identifier required for this item.
  final String? requiredCourseOrSkillId;
  /// Store pack identifier required for this item.
  final String? iapPackId;
  /// Localized price label shown by the wardrobe UI.
  final String? displayPriceLabel;

  /// Serializes this requirement to JSON-compatible values.
  Map<String, Object?> toJson() => {
    'type': type.name,
    'requiredCourseOrSkillId': requiredCourseOrSkillId,
    'iapPackId': iapPackId,
    'displayPriceLabel': displayPriceLabel,
  };

  /// Restores an unlock requirement from JSON-compatible values.
  factory UnlockRequirement.fromJson(Map<String, Object?> json) =>
      UnlockRequirement(
        type: UnlockType.values.byName(json['type']! as String),
        requiredCourseOrSkillId: json['requiredCourseOrSkillId'] as String?,
        iapPackId: json['iapPackId'] as String?,
        displayPriceLabel: json['displayPriceLabel'] as String?,
      );
}

/// Immutable, serializable appearance selection.
@immutable
class CharacterAppearanceProfile {
  const CharacterAppearanceProfile({
    this.bodyType = CharacterBodyType.male,
    this.selectedItemIds = const {},
    this.skinTone = 0xFFE0AE8A,
    this.hairColor = 0xFF493329,
    this.topColor = 0xFF527A54,
    this.bottomColor = 0xFF344A63,
    this.shoeColor = 0xFF392F2B,
    this.accentColor = 0xFFE1B95B,
    this.chestBadgeId,
  });

  /// Body silhouette variant.
  final CharacterBodyType bodyType;
  /// Selected item ID per wardrobe slot.
  final Map<WardrobeSlot, String> selectedItemIds;
  /// Skin palette color in ARGB.
  final int skinTone;
  /// Hair palette color in ARGB.
  final int hairColor;
  /// Top palette color in ARGB.
  final int topColor;
  /// Bottom palette color in ARGB.
  final int bottomColor;
  /// Shoe palette color in ARGB.
  final int shoeColor;
  /// Accent palette color in ARGB.
  final int accentColor;
  /// Optional chest badge asset ID.
  final String? chestBadgeId;

  /// Returns a copy with selected fields replaced.
  CharacterAppearanceProfile copyWith({
    CharacterBodyType? bodyType,
    Map<WardrobeSlot, String>? selectedItemIds,
    int? skinTone,
    int? hairColor,
    int? topColor,
    int? bottomColor,
    int? shoeColor,
    int? accentColor,
    String? chestBadgeId,
    bool clearChestBadge = false,
  }) => CharacterAppearanceProfile(
    bodyType: bodyType ?? this.bodyType,
    selectedItemIds: Map.unmodifiable(selectedItemIds ?? this.selectedItemIds),
    skinTone: skinTone ?? this.skinTone,
    hairColor: hairColor ?? this.hairColor,
    topColor: topColor ?? this.topColor,
    bottomColor: bottomColor ?? this.bottomColor,
    shoeColor: shoeColor ?? this.shoeColor,
    accentColor: accentColor ?? this.accentColor,
    chestBadgeId: clearChestBadge ? null : chestBadgeId ?? this.chestBadgeId,
  );

  /// Serializes this appearance to JSON-compatible values.
  Map<String, Object?> toJson() => {
    'bodyType': bodyType.name,
    'selectedItemIds': {
      for (final entry in selectedItemIds.entries)
        entry.key.name: entry.value,
    },
    'skinTone': skinTone,
    'hairColor': hairColor,
    'topColor': topColor,
    'bottomColor': bottomColor,
    'shoeColor': shoeColor,
    'accentColor': accentColor,
    'chestBadgeId': chestBadgeId,
  };

  /// Restores an appearance from JSON-compatible values.
  factory CharacterAppearanceProfile.fromJson(Map<String, Object?> json) {
    final rawSlots = json['selectedItemIds'];
    final slots = <WardrobeSlot, String>{};
    if (rawSlots is Map<String, Object?>) {
      for (final entry in rawSlots.entries) {
        if (entry.value is String) {
          final slot = WardrobeSlot.values.where((e) => e.name == entry.key);
          if (slot.isNotEmpty) slots[slot.first] = entry.value! as String;
        }
      }
    }
    int color(String key, int fallback) =>
        json[key] is int ? json[key]! as int : fallback;
    return CharacterAppearanceProfile(
      bodyType: CharacterBodyType.values.firstWhere(
        (e) => e.name == json['bodyType'],
        orElse: () => CharacterBodyType.male,
      ),
      selectedItemIds: Map.unmodifiable(slots),
      skinTone: color('skinTone', 0xFFE0AE8A),
      hairColor: color('hairColor', 0xFF493329),
      topColor: color('topColor', 0xFF527A54),
      bottomColor: color('bottomColor', 0xFF344A63),
      shoeColor: color('shoeColor', 0xFF392F2B),
      accentColor: color('accentColor', 0xFFE1B95B),
      chestBadgeId: json['chestBadgeId'] as String?,
    );
  }
}

/// Reads and persists the appearance inside the existing game save.
final characterAppearanceProvider =
    NotifierProvider<CharacterAppearanceNotifier, CharacterAppearanceProfile>(
  CharacterAppearanceNotifier.new,
);

/// Riverpod owner for the active player's persisted appearance.
class CharacterAppearanceNotifier extends Notifier<CharacterAppearanceProfile> {
  @override
  CharacterAppearanceProfile build() {
    final appearance =
        ref.watch(gameSessionProvider)?.player.appearance ??
        const <String, Object?>{};
    final raw = appearance['modular'];
    if (raw is Map) {
      return CharacterAppearanceProfile.fromJson(
        Map<String, Object?>.from(raw),
      );
    }
    if (appearance.containsKey('bodyType')) {
      return CharacterAppearanceProfile.fromJson(appearance);
    }
    return const CharacterAppearanceProfile();
  }

  /// Updates the in-memory appearance and schedules the game save.
  void update(CharacterAppearanceProfile next) {
    state = next;
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    final appearance = <String, Object?>{
      ...current.player.appearance,
      'modular': next.toJson(),
    };
    session.currentState = current.copyWith(
      player: current.player.copyWith(appearance: appearance),
    );
    session.scheduleSave();
  }
}

/// Loads the progression mappings and evaluates wardrobe entitlements.
final wardrobeEntitlementProvider = FutureProvider<WardrobeEntitlement>((ref) async {
  final game = ref.watch(gameSessionProvider);
  final unlockMap = jsonDecode(
    await rootBundle.loadString('game_assets/runtime/data/course_unlock_map.json'),
  ) as Map<String, dynamic>;
  final skillTree = jsonDecode(
    await rootBundle.loadString('game_assets/runtime/data/skill_tree.json'),
  ) as Map<String, dynamic>;

  final courseParts = <String, Set<String>>{};
  final courseId = unlockMap['courseId'];
  final rawParts = unlockMap['parts'];
  if (courseId is String && rawParts is Map<String, dynamic>) {
    courseParts[courseId] = rawParts.keys.whereType<String>().toSet();
  }
  final skillIds = <String>{};
  final tracks = skillTree['tracks'];
  if (tracks is List) {
    for (final track in tracks.whereType<Map<String, dynamic>>()) {
      final stages = track['stages'];
      if (stages is! List) continue;
      for (final stage in stages.whereType<Map<String, dynamic>>()) {
        if (stage['stage_id'] is String) skillIds.add(stage['stage_id'] as String);
        final units = stage['units'];
        if (units is List) {
          for (final unit in units.whereType<Map<String, dynamic>>()) {
            if (unit['unit_id'] is String) skillIds.add(unit['unit_id'] as String);
          }
        }
      }
    }
  }

  final completedKeys = <String>{};
  final rawLegacyKeys = game?.unlocks.courseProgress['completedPartKeys'];
  if (rawLegacyKeys is List) {
    completedKeys.addAll(rawLegacyKeys.whereType<String>());
  }
  for (final value in game?.unlocks.courseProgress.values ?? const <Object?>[]) {
    if (value is Map<String, Object?> &&
        value['courseId'] is String &&
        value['partId'] is String &&
        (value['examPassed'] == true ||
         (value['understoodSectionIds'] is List &&
          (value['understoodSectionIds'] as List).isNotEmpty))) {
      completedKeys.add('${value['courseId']}::${value['partId']}');
    }
  }
  final completedCourses = <String>{};
  for (final entry in courseParts.entries) {
    if (entry.value.isNotEmpty &&
        entry.value.every((part) => completedKeys.contains('${entry.key}::$part'))) {
      completedCourses.add(entry.key);
    }
  }
  return WardrobeEntitlement.fromProgressData(
    courseUnlockMap: Map<String, Object?>.from(unlockMap),
    courseProgress: game?.unlocks.courseProgress ?? const {},
    completedUnitIds: game?.academyProgress.completedUnitIds ?? const {},
    completedStageIds: game?.academyProgress.completedStageIds ?? const {},
    validSkillIds: skillIds,
  );
});

/// Evaluates wardrobe rewards against authoritative persisted progress.
class WardrobeEntitlement {
  /// Creates an entitlement snapshot from the shipped course and skill data.
  factory WardrobeEntitlement.fromProgressData({
    required Map<String, Object?> courseUnlockMap,
    required Map<String, Object?> courseProgress,
    required Set<String> completedUnitIds,
    required Set<String> completedStageIds,
    Set<String> validSkillIds = const {},
  }) {
    final courseId = courseUnlockMap['courseId'];
    final rawParts = courseUnlockMap['parts'];
    final partIds = rawParts is Map
        ? rawParts.keys.whereType<String>().toSet()
        : <String>{};
    final completedCourseIds = <String>{};
    final explicitCourses = courseProgress['completedCourseIds'];
    if (explicitCourses is List) {
      completedCourseIds.addAll(explicitCourses.whereType<String>());
    }

    final completedPartKeys = <String>{};
    final rawCompletedParts = courseProgress['completedPartKeys'];
    if (rawCompletedParts is List) {
      completedPartKeys.addAll(rawCompletedParts.whereType<String>());
    }

    if (courseId is String && partIds.isNotEmpty) {
      final allPartsComplete = partIds.every(
        (partId) =>
            completedPartKeys.contains('$courseId::$partId') ||
            completedPartKeys.contains('$courseId/$partId'),
      );
      if (allPartsComplete) completedCourseIds.add(courseId);
    }

    // Only course IDs present in the shipped unlock map can grant rewards.
    final mappedCourseIds = courseId is String && partIds.isNotEmpty
        ? {courseId}
        : <String>{};
    completedCourseIds.retainAll(mappedCourseIds);

    return WardrobeEntitlement(
      completedUnitIds: completedUnitIds,
      completedStageIds: completedStageIds,
      completedCourseIds: completedCourseIds,
      validSkillIds: validSkillIds,
    );
  }

  /// Creates an entitlement snapshot from already-resolved progress.
  WardrobeEntitlement({
    required this.completedUnitIds,
    required this.completedStageIds,
    required this.completedCourseIds,
    this.validSkillIds = const {},
  });

  /// Completed Academy unit identifiers.
  final Set<String> completedUnitIds;
  /// Completed Academy stage identifiers.
  final Set<String> completedStageIds;
  /// Completed course identifiers validated against the course mapping.
  final Set<String> completedCourseIds;
  /// Known unit and stage identifiers loaded from the skill-tree asset.
  final Set<String> validSkillIds;
  final Set<String> _devPreviewPacks = {};

  /// Whether the player currently satisfies [requirement].
  bool isUnlocked(UnlockRequirement requirement) => switch (requirement.type) {
    UnlockType.freeBasic => true,
    UnlockType.courseReward =>
      requirement.requiredCourseOrSkillId != null &&
          completedCourseIds.contains(requirement.requiredCourseOrSkillId),
    UnlockType.skillMilestone =>
      requirement.requiredCourseOrSkillId != null &&
          validSkillIds.contains(requirement.requiredCourseOrSkillId) &&
          (completedUnitIds.contains(requirement.requiredCourseOrSkillId) ||
           completedStageIds.contains(requirement.requiredCourseOrSkillId)),
    UnlockType.iapPack =>
      requirement.iapPackId != null &&
          _devPreviewPacks.contains(requirement.iapPackId),
  };

  /// Enables an IAP pack only for local development previews.
  void unlockPackForDevPreview(String packId) {
    _devPreviewPacks.add(packId);
  }

  /// Revokes a local development preview entitlement.
  void lockPackForDevPreview(String packId) {
    _devPreviewPacks.remove(packId);
  }
}


/// Persisted player movement preference.
final playerControlModeProvider =
    NotifierProvider<PlayerControlModeNotifier, PlayerControlMode>(
  PlayerControlModeNotifier.new,
);

/// Persists and exposes the selected player-control mode.
class PlayerControlModeNotifier extends Notifier<PlayerControlMode> {
  @override
  PlayerControlMode build() {
    final raw = ref.watch(gameSessionProvider)?.settings.additionalFields[
      'playerControlMode'
    ];
    return PlayerControlMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => PlayerControlMode.hybridTap,
    );
  }

  /// Changes the mode and schedules the game save.
  void update(PlayerControlMode mode) {
    state = mode;
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    session.currentState = current.copyWith(
      settings: current.settings.copyWith(
        additionalFields: {
          ...current.settings.additionalFields,
          'playerControlMode': mode.name,
        },
      ),
    );
    session.scheduleSave();
  }
}
// dart format on
