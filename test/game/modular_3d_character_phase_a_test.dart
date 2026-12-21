import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';

void main() {
  group('Character appearance serialization', () {
    test('round trips selected wardrobe slots and palette', () {
      const profile = CharacterAppearanceProfile(
        bodyType: CharacterBodyType.female,
        selectedItemIds: {WardrobeSlot.hair: 'hair_short_01'},
        skinTone: 0xFFCC9977,
        chestBadgeId: 'academy_badge',
      );
      final restored = CharacterAppearanceProfile.fromJson(profile.toJson());
      expect(restored.bodyType, CharacterBodyType.female);
      expect(restored.selectedItemIds[WardrobeSlot.hair], 'hair_short_01');
      expect(restored.skinTone, 0xFFCC9977);
      expect(restored.chestBadgeId, 'academy_badge');
    });
  });

  group('Wardrobe entitlements', () {
    test('free, course and skill milestones use actual progress ids', () {
      final entitlement = WardrobeEntitlement(
        completedUnitIds: {'T1_E01'},
        completedStageIds: {'T1_S1'},
        completedCourseIds: {'indoor_basics'},
        validSkillIds: {'T1_E01', 'T1_S1'},
      );
      expect(entitlement.isUnlocked(
        const UnlockRequirement(type: UnlockType.freeBasic),
      ), isTrue);
      expect(entitlement.isUnlocked(const UnlockRequirement(
        type: UnlockType.courseReward,
        requiredCourseOrSkillId: 'indoor_basics',
      )), isTrue);
      expect(entitlement.isUnlocked(const UnlockRequirement(
        type: UnlockType.skillMilestone,
        requiredCourseOrSkillId: 'T1_E01',
      )), isTrue);
    });

    test('IAP remains locked until explicitly enabled for preview', () {
      final entitlement = WardrobeEntitlement(
        completedUnitIds: const {},
        completedStageIds: const {},
        completedCourseIds: const {},
      );
      const pack = UnlockRequirement(
        type: UnlockType.iapPack,
        iapPackId: 'founder_pack',
        displayPriceLabel: 'Preview',
      );
      expect(entitlement.isUnlocked(pack), isFalse);
      entitlement.unlockPackForDevPreview('founder_pack');
      expect(entitlement.isUnlocked(pack), isTrue);
    });
  });
}
