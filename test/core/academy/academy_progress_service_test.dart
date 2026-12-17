import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';

Map<String, Object?> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  late AcademySkillTree tree;
  late ProductCatalog growshop;

  setUpAll(() {
    tree = AcademySkillTree.fromJson(
      _readJson('game_assets/runtime/data/skill_tree.json'),
    );
    growshop = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/growshop_catalog.json'),
    );
  });

  test(
    'AcademyProgressState round-trips JSON and preserves unknown fields',
    () {
      final original = AcademyProgressState.fromJson(<String, Object?>{
        'completedUnitIds': ['T1_S1_U2', 'T1_E01'],
        'completedStageIds': ['T1_S1'],
        'completedSeminarIds': ['SEM_01'],
        'understoodSectionKeys': ['T1_E01::sec_1'],
        'unlockedCategories': ['tents_t1'],
        'growModeUnlocked': true,
        'futureField': 'keep-me',
      });
      expect(original.completedUnlockIds, {'T1_E01', 'T1_S1_U2', 'SEM_01'});
      final json = original.toJson();
      expect(json['completedUnitIds'], ['T1_E01', 'T1_S1_U2']);
      expect(json['futureField'], 'keep-me');
      final restored = AcademyProgressState.fromJson(json);
      expect(restored.growModeUnlocked, isTrue);
      expect(restored.additionalFields['futureField'], 'keep-me');
      expect(
        () => AcademyProgressState.fromJson({'growModeUnlocked': 'yes'}),
        throwsFormatException,
      );
    },
  );

  test(
    'MVP core tracks are exactly T1, T8, T9 and Tier-1 entry stages match',
    () {
      final coreTracks = AcademyProgressService.mvpCoreTracks(tree);
      expect(coreTracks.map((t) => t.id).toList(), ['T1', 'T8', 'T9']);
      expect(AcademyProgressService.mvpCoreEntryStageIds(tree), {
        'T1_S1',
        'T8_S1',
        'T9_S1',
      });
      expect(tree.trackById('T1')?.title, isNotEmpty);
      expect(tree.stageById('T1_S1')?.tier, 1);
      expect(tree.stageById('missing'), isNull);
      expect(tree.trackById('missing'), isNull);
    },
  );

  test('OR product unlocks, unit/stage completion and GrowModeUnlocked', () {
    var progress = AcademyProgressState.empty;
    final tent = growshop.productById('tent_t1_01')!;
    expect(AcademyProgressService.isProductUnlocked(tent, progress), isFalse);

    progress = AcademyProgressService.markSectionUnderstood(
      progress: progress,
      unitId: 'T1_E01',
      sectionId: 'basis',
    );
    expect(progress.understoodSectionKeys, contains('T1_E01::basis'));
    // Idempotent duplicate mark returns same state.
    expect(
      AcademyProgressService.markSectionUnderstood(
        progress: progress,
        unitId: 'T1_E01',
        sectionId: 'basis',
      ),
      same(progress),
    );

    // Rejected when examsEnabled and examPassed is false.
    final blocked = AcademyProgressService.completeUnit(
      tree: tree,
      unitId: 'T1_E01',
      progress: progress,
      examsEnabled: true,
      examPassed: false,
      allBaseSectionsUnderstood: true,
    );
    expect(blocked.changed, isFalse);

    // Succeeds when examsEnabled is false and sections understood.
    final completedUnit = AcademyProgressService.completeUnit(
      tree: tree,
      unitId: 'T1_E01',
      progress: progress,
      examsEnabled: false,
      examPassed: false,
      allBaseSectionsUnderstood: true,
    );
    expect(completedUnit.changed, isTrue);
    progress = completedUnit.progress;
    expect(progress.completedUnitIds, contains('T1_E01'));

    // Duplicate unit completion is idempotent.
    final dup = AcademyProgressService.completeUnit(
      tree: tree,
      unitId: 'T1_E01',
      progress: progress,
      examsEnabled: true,
      examPassed: true,
      allBaseSectionsUnderstood: true,
    );
    expect(dup.changed, isFalse);

    // Stage T1_S2 is locked until prerequisite T1_S1 is done.
    final stageS2 = tree.stageById('T1_S2')!;
    expect(AcademyProgressService.isStageUnlocked(stageS2, progress), isFalse);
    expect(
      AcademyProgressService.completeStage(
        tree: tree,
        stageId: 'T1_S2',
        progress: progress,
        examsEnabled: false,
        examPassed: true,
      ).changed,
      isFalse,
    );

    // Complete all Tier-1 units and stages for T1_S1, T8_S1, T9_S1.
    final events = <GameEvent>[];
    for (final stageId in const ['T1_S1', 'T8_S1', 'T9_S1']) {
      final stage = tree.stageById(stageId)!;
      for (final unit in stage.units) {
        progress = AcademyProgressService.completeUnit(
          tree: tree,
          unitId: unit.id,
          progress: progress,
          examsEnabled: true,
          examPassed: true,
          allBaseSectionsUnderstood: true,
        ).progress;
      }
      final stageRes = AcademyProgressService.completeStage(
        tree: tree,
        stageId: stageId,
        progress: progress,
        examsEnabled: true,
        examPassed: true,
      );
      expect(stageRes.changed, isTrue);
      progress = stageRes.progress;
      events.addAll(stageRes.events);
    }

    expect(progress.growModeUnlocked, isTrue);
    expect(events.whereType<GrowModeUnlocked>(), hasLength(1));
    expect(AcademyProgressService.isProductUnlocked(tent, progress), isTrue);
    expect(AcademyProgressService.isStageUnlocked(stageS2, progress), isTrue);

    // Unknown IDs throw ArgumentError.
    expect(
      () => AcademyProgressService.completeUnit(
        tree: tree,
        unitId: 'NO_SUCH_UNIT',
        progress: progress,
        examsEnabled: true,
        examPassed: true,
        allBaseSectionsUnderstood: true,
      ),
      throwsArgumentError,
    );
    expect(
      () => AcademyProgressService.completeStage(
        tree: tree,
        stageId: 'NO_SUCH_STAGE',
        progress: progress,
        examsEnabled: true,
        examPassed: true,
      ),
      throwsArgumentError,
    );

    // Debug unlock helper unlocks all MVP entry stages and emits GrowModeUnlocked once.
    final quick = AcademyProgressService.unlockMvpCoreEntry(
      tree: tree,
      progress: AcademyProgressState.empty,
    );
    expect(quick.progress.growModeUnlocked, isTrue);
    expect(quick.events.whereType<GrowModeUnlocked>(), hasLength(1));
  });

  test('migrates frozen v7 and v8 fixtures cleanly to schema v9', () {
    final v7 = _readJson('test/fixtures/save/v7.json');
    final v8 = _readJson('test/fixtures/save/v8.json');

    final fromV7 = GameState.fromJson(v7);
    expect(fromV7.schemaVersion, SaveMigrator.currentVersion);
    expect(fromV7.academyProgress.completedUnitIds, isEmpty);

    final fromV8 = GameState.fromJson(v8);
    expect(fromV8.schemaVersion, SaveMigrator.currentVersion);
    expect(fromV8.unlocks.categories, contains('genetics'));
    expect(fromV8.academyProgress.growModeUnlocked, isFalse);

    // Invalid academy object in v8 save is rejected cleanly.
    final brokenV8 = Map<String, Object?>.from(v8)..['academy'] = 'invalid';
    expect(() => SaveMigrator.migrate(brokenV8), throwsFormatException);

    // Fresh state starts at current schema version.
    final fresh = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 16, 8),
      rng: SeededRng(12),
    );
    expect(fresh.schemaVersion, SaveMigrator.currentVersion);
  });
}
