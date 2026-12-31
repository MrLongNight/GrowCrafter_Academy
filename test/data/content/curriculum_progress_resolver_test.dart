import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/data/content/curriculum_progress_resolver.dart';

void main() {
  Map<String, Object?> tree() => {
    'tracks': [
      {
        'track_id': 'T1',
        'stages': [
          {
            'stage_id': 'T1_S1',
            'prerequisite_stage_ids': <String>[],
            'units': [
              {
                'unit_id': 'T1_E01',
                'unlocks_categories': ['soil', 'pots'],
              },
            ],
          },
          {
            'stage_id': 'T1_S2',
            'prerequisite_stage_ids': ['T1_S1'],
            'units': [
              {
                'unit_id': 'T1_E02',
                'unlocks_categories': ['lighting'],
              },
            ],
          },
          {
            'stage_id': 'T1_S3',
            'prerequisite_stage_ids': ['T1_S2'],
            'units': [
              {
                'unit_id': 'T1_E03',
                'unlocks_categories': ['meters'],
              },
            ],
          },
        ],
      },
      {
        'track_id': 'T2',
        'stages': [
          {
            'stage_id': 'T2_S1',
            'prerequisite_stage_ids': <String>[],
            'units': [
              {
                'unit_id': 'T2_E01',
                'unlocks_categories': ['outdoor'],
              },
            ],
          },
        ],
      },
    ],
  };

  test('unlocks only stages without unmet prerequisites', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: tree(),
      passedStageIds: {},
    );
    expect(result.unlockedStageIds, {'T1_S1', 'T2_S1'});
  });

  test('passing a stage unlocks its direct successor', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: tree(),
      passedStageIds: {'T1_S1'},
    );
    expect(result.unlockedStageIds, {'T1_S1', 'T1_S2', 'T2_S1'});
  });

  test('does not skip an unmet intermediate prerequisite', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: tree(),
      passedStageIds: {'T1_S2'},
    );
    expect(result.unlockedStageIds, {'T1_S1', 'T2_S1'});
  });

  test('exposes units and categories only for unlocked stages', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: tree(),
      passedStageIds: {'T1_S1'},
    );
    expect(result.unlockedUnitIds, {'T1_E01', 'T1_E02', 'T2_E01'});
    expect(result.unlockedCategories, {'soil', 'pots', 'lighting', 'outdoor'});
    expect(result.unlockedCategories, isNot(contains('meters')));
  });

  test('returns empty immutable results for a missing tracks field', () {
    final result = CurriculumProgressResolver.resolve(
      skillTree: {},
      passedStageIds: {},
    );
    expect(result.unlockedStageIds, isEmpty);
    expect(() => result.unlockedStageIds.add('T1_S1'), throwsUnsupportedError);
  });
}
