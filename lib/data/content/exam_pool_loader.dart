import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:growcrafter_academy/core/courses/exam_question.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';

/// Describes why a question pool could not be loaded.
enum ExamPoolLoadError {
  /// The requested asset does not exist in the bundle.
  missingAsset,

  /// The asset is not valid JSON.
  invalidJson,

  /// The JSON does not satisfy the exam-pool schema.
  invalidPool,

  /// The pool does not contain enough unique questions.
  insufficientQuestions,
}

/// A loaded pool and its reproducibly selected questions, or a safe failure.
final class ExamPoolLoadResult {
  const ExamPoolLoadResult._({
    this.pool,
    this.questions = const [],
    this.error,
  });

  /// Creates a successful result.
  factory ExamPoolLoadResult.success({
    required ExamPool pool,
    required List<ExamQuestion> questions,
  }) => ExamPoolLoadResult._(
    pool: pool,
    questions: List<ExamQuestion>.unmodifiable(questions),
  );

  /// Creates a failed result without exposing partially parsed questions.
  factory ExamPoolLoadResult.failure(ExamPoolLoadError error) =>
      ExamPoolLoadResult._(error: error);

  /// The validated source pool, when loading succeeded.
  final ExamPool? pool;

  /// The deterministic selection; each source question appears at most once.
  final List<ExamQuestion> questions;

  /// Failure reason, or null on success.
  final ExamPoolLoadError? error;

  /// Whether a complete pool was loaded and selected.
  bool get isSuccess => pool != null && error == null;
}

/// Loads reviewed question-pool assets and selects questions reproducibly.
final class ExamPoolLoader {
  /// Creates a loader using [rootBundle] unless a test bundle is supplied.
  ExamPoolLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Loads a unit pool and selects five questions for tiers 1/2 or six for 3.
  Future<ExamPoolLoadResult> loadPartPool({
    required String courseId,
    required String partId,
    required String language,
    required int tier,
    required int seed,
  }) async {
    if (!_validSegment(courseId) ||
        !_validSegment(partId) ||
        !_validLanguage(language) ||
        tier < 1 ||
        tier > 3 ||
        seed < 0) {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
    }
    final path =
        'game_assets/runtime/content/$language/$courseId/${partId}_pool.json';
    return _load(
      path: path,
      expectedId: null,
      expectedPartId: partId,
      tier: tier,
      seed: seed,
      minimumSize: 20,
    );
  }

  /// Loads a course-level final pool and selects six tier-3 questions.
  Future<ExamPoolLoadResult> loadCourseExamPool({
    required String courseId,
    required String language,
    required int seed,
  }) async {
    if (!_validSegment(courseId) || !_validLanguage(language) || seed < 0) {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
    }
    final path =
        'game_assets/runtime/content/$language/$courseId/${courseId}_exam_pool.json';
    return _load(
      path: path,
      expectedId: null,
      expectedPartId: null,
      tier: 3,
      seed: seed,
      minimumSize: 35,
    );
  }

  Future<ExamPoolLoadResult> _load({
    required String path,
    required String? expectedId,
    required String? expectedPartId,
    required int tier,
    required int seed,
    required int minimumSize,
  }) async {
    final String source;
    try {
      source = await _bundle.loadString(path);
    } on FlutterError {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.missingAsset);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidJson);
    }
    if (decoded is! Map) {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
    }

    try {
      final json = <String, Object?>{
        for (final entry in decoded.entries)
          if (entry.key is String) entry.key as String: entry.value,
      };
      if (json.length != decoded.length) {
        return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
      }
      final pool = ExamPool.fromJson(json);
      if ((expectedId != null && pool.id != expectedId) ||
          pool.questions.length < minimumSize ||
          (expectedPartId != null &&
              pool.questions.any(
                (question) => question.partId != expectedPartId,
              ))) {
        return ExamPoolLoadResult.failure(
          ExamPoolLoadError.insufficientQuestions,
        );
      }
      final count = tier == 3 ? 6 : 5;
      final selected = List<ExamQuestion>.of(pool.questions);
      final rng = SeededRng(seed).fork('exam-pool/${pool.id}/tier/$tier');
      for (var index = selected.length - 1; index > 0; index--) {
        final other = rng.nextInt(index + 1);
        final value = selected[index];
        selected[index] = selected[other];
        selected[other] = value;
      }
      return ExamPoolLoadResult.success(
        pool: pool,
        questions: selected.take(count).toList(growable: false),
      );
    } on FormatException {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
    } on ArgumentError {
      return ExamPoolLoadResult.failure(ExamPoolLoadError.invalidPool);
    }
  }

  static bool _validLanguage(String value) => value == 'de' || value == 'en';

  static bool _validSegment(String value) =>
      value.isNotEmpty &&
      value != '.' &&
      value != '..' &&
      !value.contains('/') &&
      !value.contains(r'\\');
}
