import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/exam_question.dart';
import 'package:growcrafter_academy/data/content/exam_pool_loader.dart';

class _MapAssetBundle extends CachingAssetBundle {
  _MapAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final value = assets[key];
    if (value == null) {
      throw FlutterError('Asset not found: $key');
    }
    final bytes = utf8.encode(value);
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = assets[key];
    if (value == null) {
      throw FlutterError('Asset not found: $key');
    }
    return value;
  }
}

Map<String, Object?> _question(int index, {String partId = 'T1_E01'}) =>
    <String, Object?>{
      'id': 'question_$index',
      'partId': partId,
      'sectionRef': 'section_$index',
      'text': 'Question $index?',
      'answers': ['A', 'B', 'C', 'D'],
      'correctIndex': index % 4,
      'explanation': 'Explanation $index.',
      'difficulty': const ['easy', 'medium', 'hard'][index % 3],
      'sources': ['https://example.org/$index', 'https://example.net/$index'],
      'reviewStatus': ContentReviewStatus.needsReview.name,
    };

Map<String, Object?> _pool(int count, {String id = 'T1_E01_pool'}) =>
    <String, Object?>{'id': id, 'questions': List.generate(count, _question)};

void main() {
  const partPath = 'game_assets/runtime/content/de/T1_S1/T1_E01_pool.json';
  const examPath = 'game_assets/runtime/content/de/T1_S1/T1_S1_exam_pool.json';

  group('ExamPoolLoader', () {
    test('selects five unique tier-1 questions deterministically', () async {
      final bundle = _MapAssetBundle({partPath: jsonEncode(_pool(20))});
      final loader = ExamPoolLoader(bundle: bundle);

      final first = await loader.loadPartPool(
        courseId: 'T1_S1',
        partId: 'T1_E01',
        language: 'de',
        tier: 1,
        seed: 42,
      );
      final repeated = await loader.loadPartPool(
        courseId: 'T1_S1',
        partId: 'T1_E01',
        language: 'de',
        tier: 1,
        seed: 42,
      );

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
        first.questions,
        everyElement(
          isA<ExamQuestion>().having(
            (question) => question.reviewStatus,
            'reviewStatus',
            ContentReviewStatus.needsReview,
          ),
        ),
      );
    });

    test('selects five questions for tier 2 and six for tier 3', () async {
      final loader = ExamPoolLoader(
        bundle: _MapAssetBundle({partPath: jsonEncode(_pool(20))}),
      );
      for (final tier in [2, 3]) {
        final result = await loader.loadPartPool(
          courseId: 'T1_S1',
          partId: 'T1_E01',
          language: 'de',
          tier: tier,
          seed: 7,
        );
        expect(result.questions, hasLength(tier == 3 ? 6 : 5));
      }
    });

    test(
      'loads the course exam pool and selects six tier-3 questions',
      () async {
        final bundle = _MapAssetBundle({
          examPath: jsonEncode(_pool(35, id: 'T1_S1_exam')),
        });
        final result = await ExamPoolLoader(bundle: bundle)
            .loadCourseExamPool(courseId: 'T1_S1', language: 'de', seed: 99);

        expect(result.isSuccess, isTrue);
        expect(result.pool?.questions, hasLength(35));
        expect(result.questions, hasLength(6));
      },
    );

    test('returns a clean missing-asset failure', () async {
      final result = await ExamPoolLoader(bundle: _MapAssetBundle(const {}))
          .loadPartPool(
            courseId: 'T1_S1',
            partId: 'T1_E01',
            language: 'de',
            tier: 1,
            seed: 1,
          );

      expect(result.isSuccess, isFalse);
      expect(result.error, ExamPoolLoadError.missingAsset);
      expect(result.questions, isEmpty);
    });

    test('rejects malformed JSON and incomplete pools', () async {
      final malformed =
          await ExamPoolLoader(bundle: _MapAssetBundle({partPath: '{invalid'}))
              .loadPartPool(
                courseId: 'T1_S1',
                partId: 'T1_E01',
                language: 'de',
                tier: 1,
                seed: 1,
              );
      final incomplete =
          await ExamPoolLoader(
            bundle: _MapAssetBundle({partPath: jsonEncode(_pool(19))}),
          ).loadPartPool(
            courseId: 'T1_S1',
            partId: 'T1_E01',
            language: 'de',
            tier: 1,
            seed: 1,
          );

      expect(malformed.error, ExamPoolLoadError.invalidJson);
      expect(incomplete.error, ExamPoolLoadError.insufficientQuestions);
      expect(incomplete.questions, isEmpty);
    });

    test(
      'rejects a pool containing another part or invalid arguments',
      () async {
        final mixed = _pool(20)
          ..['questions'] = [
            ...List.generate(19, _question),
            _question(20, partId: 'T1_E02'),
          ];
        final loader = ExamPoolLoader(
          bundle: _MapAssetBundle({partPath: jsonEncode(mixed)}),
        );
        final wrongPart = await loader.loadPartPool(
          courseId: 'T1_S1',
          partId: 'T1_E01',
          language: 'de',
          tier: 1,
          seed: 1,
        );
        final invalidTier = await loader.loadPartPool(
          courseId: 'T1_S1',
          partId: 'T1_E01',
          language: 'de',
          tier: 4,
          seed: 1,
        );

        expect(wrongPart.error, ExamPoolLoadError.insufficientQuestions);
        expect(invalidTier.error, ExamPoolLoadError.invalidPool);
      },
    );

    test(
      'rejects duplicate question IDs without returning partial results',
      () async {
        final duplicateIds = _pool(20);
        final questions = List<Map<String, Object?>>.from(
          duplicateIds['questions']! as List,
        );
        questions[1] = Map<String, Object?>.from(questions[0]);
        duplicateIds['questions'] = questions;

        final result =
            await ExamPoolLoader(
              bundle: _MapAssetBundle({partPath: jsonEncode(duplicateIds)}),
            ).loadPartPool(
              courseId: 'T1_S1',
              partId: 'T1_E01',
              language: 'de',
              tier: 1,
              seed: 1,
            );

        expect(result.isSuccess, isFalse);
        expect(result.error, ExamPoolLoadError.invalidPool);
        expect(result.pool, isNull);
        expect(result.questions, isEmpty);
      },
    );
  });
}
