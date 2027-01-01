import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/data/content/exam_pool_loader.dart';

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final source = assets[key];
    if (source == null) throw FlutterError('Missing test asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(source)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final source = assets[key];
    if (source == null) throw FlutterError('Missing test asset: $key');
    return source;
  }
}

Map<String, Object?> _question(int index) => {
  'id': 'q$index',
  'partId': 'T1_E01',
  'sectionRef': 'section_$index',
  'text': 'Question $index?',
  'answers': ['A', 'B', 'C', 'D'],
  'correctIndex': index % 4,
  'explanation': 'Explanation $index.',
  'difficulty': ['easy', 'medium', 'hard'][index % 3],
  'sources': ['source-a-$index', 'source-b-$index'],
  'reviewStatus': ContentReviewStatus.approved.name,
};

Map<String, Object?> _pool(int count) => {
  'id': 'T1_E01_pool',
  'questions': List.generate(count, _question),
};

void main() {
  const path = 'game_assets/runtime/content/de/T1_S1/T1_E01_pool.json';

  Future<ExamPoolLoadResult> load(Map<String, String> assets, {int seed = 7}) =>
      ExamPoolLoader(bundle: _MemoryAssetBundle(assets)).loadPartPool(
        courseId: 'T1_S1',
        partId: 'T1_E01',
        language: 'de',
        tier: 1,
        seed: seed,
      );

  group('ExamPoolLoader edge cases', () {
    test('reports a missing asset without exposing partial data', () async {
      final result = await load(const {});

      expect(result.error, ExamPoolLoadError.missingAsset);
      expect(result.pool, isNull);
      expect(result.questions, isEmpty);
    });

    test('distinguishes malformed JSON from an invalid pool', () async {
      final malformed = await load({path: '{"questions":'});
      final invalid = await load({
        path: jsonEncode({'id': 'broken'}),
      });

      expect(malformed.error, ExamPoolLoadError.invalidJson);
      expect(invalid.error, ExamPoolLoadError.invalidPool);
      expect(invalid.questions, isEmpty);
    });

    test('rejects a pool below the minimum question count', () async {
      final result = await load({path: jsonEncode(_pool(19))});

      expect(result.error, ExamPoolLoadError.insufficientQuestions);
      expect(result.pool, isNull);
      expect(result.questions, isEmpty);
    });

    test('rejects duplicate IDs as an invalid pool', () async {
      final pool = _pool(20);
      final questions = List<Map<String, Object?>>.from(
        pool['questions']! as List,
      );
      questions[1] = Map<String, Object?>.from(questions.first);
      pool['questions'] = questions;

      final result = await load({path: jsonEncode(pool)});

      expect(result.error, ExamPoolLoadError.invalidPool);
      expect(result.pool, isNull);
      expect(result.questions, isEmpty);
    });

    test(
      'selects the same unique questions for the same SeededRng seed',
      () async {
        final source = {path: jsonEncode(_pool(20))};
        final first = await load(source, seed: 912);
        final repeated = await load(source, seed: 912);
        final otherSeed = await load(source, seed: 913);

        expect(first.isSuccess, isTrue);
        expect(first.questions, hasLength(5));
        expect(
          first.questions.map((question) => question.id).toSet(),
          hasLength(5),
        );
        expect(
          first.questions.map((question) => question.id),
          repeated.questions.map((question) => question.id),
        );
        expect(
          first.questions.map((question) => question.id),
          isNot(otherSeed.questions.map((question) => question.id)),
        );
      },
    );
  });
}
