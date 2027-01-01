import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/data/content/curriculum_progress_resolver.dart';

Map<String, Object?> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  test('product unlock_any_of uses OR semantics for unit and seminar IDs', () {
    final catalog = ProductCatalog.fromJson(
      _readJson('game_assets/runtime/data/growshop_catalog.json'),
    );
    final product = catalog.products.firstWhere(
      (entry) => entry.unlockAnyOf.length > 1,
    );
    expect(product.isUnlockedBy({product.unlockAnyOf.first}), isTrue);
    expect(product.isUnlockedBy({}), isFalse);
  });

  test('empty prerequisite lists unlock entry stages', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: {
        'tracks': [
          {
            'stages': [
              {
                'stage_id': 'ENTRY',
                'prerequisite_stage_ids': <String>[],
                'units': [
                  {'unit_id': 'UNIT', 'unlocks_categories': <String>[]},
                ],
              },
            ],
          },
        ],
      },
      passedStageIds: {},
    );
    expect(result.unlockedStageIds, {'ENTRY'});
    expect(result.unlockedUnitIds, {'UNIT'});
  });

  test(
    'unknown passed IDs do not unlock stages with unknown prerequisites',
    () {
      final result = CurriculumProgressResolver.resolve(
        skillTree: {
          'tracks': [
            {
              'stages': [
                {
                  'stage_id': 'LOCKED',
                  'prerequisite_stage_ids': ['MISSING'],
                  'units': [
                    {'unit_id': 'UNIT'},
                  ],
                },
              ],
            },
          ],
        },
        passedStageIds: {'MISSING', 'UNRELATED'},
      );
      expect(result.unlockedStageIds, isEmpty);
      expect(result.unlockedUnitIds, isEmpty);
    },
  );

  test('Grow Mode unlocks only after all MVP Tier-1 stages complete', () {
    final tree = AcademySkillTree.fromJson(
      _readJson('game_assets/runtime/data/skill_tree.json'),
    );
    var progress = AcademyProgressState.empty;
    for (final stageId in const ['T1_S1', 'T8_S1']) {
      final stage = tree.stageById(stageId)!;
      for (final unit in stage.units) {
        progress = AcademyProgressService.completeUnit(
          tree: tree,
          unitId: unit.id,
          progress: progress,
          examsEnabled: false,
          examPassed: false,
          allBaseSectionsUnderstood: true,
        ).progress;
      }
      progress = AcademyProgressService.completeStage(
        tree: tree,
        stageId: stageId,
        progress: progress,
        examsEnabled: false,
        examPassed: false,
      ).progress;
    }
    expect(progress.growModeUnlocked, isFalse);

    final finalStage = tree.stageById('T9_S1')!;
    for (final unit in finalStage.units) {
      progress = AcademyProgressService.completeUnit(
        tree: tree,
        unitId: unit.id,
        progress: progress,
        examsEnabled: false,
        examPassed: false,
        allBaseSectionsUnderstood: true,
      ).progress;
    }
    final result = AcademyProgressService.completeStage(
      tree: tree,
      stageId: 'T9_S1',
      progress: progress,
      examsEnabled: false,
      examPassed: false,
    );
    expect(result.progress.growModeUnlocked, isTrue);
  });
}
