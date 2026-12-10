import 'package:growcrafter_academy/core/config/exam_config.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// Difficulty level of a course exam question.
enum ExamDifficulty {
  /// Introductory question.
  easy,

  /// Standard question.
  medium,

  /// Challenging question.
  hard,
}

/// A validated, sourced question in a course-part pool.
final class ExamQuestion {
  /// Creates a validated multiple-choice question.
  ExamQuestion({
    required this.id,
    required this.partId,
    required this.sectionRef,
    required this.text,
    required List<String> answers,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
    required List<String> sources,
    required this.reviewStatus,
  }) : answers = List.unmodifiable(answers),
       sources = List.unmodifiable(sources) {
    if (id.trim().isEmpty ||
        partId.trim().isEmpty ||
        sectionRef.trim().isEmpty ||
        text.trim().isEmpty ||
        explanation.trim().isEmpty ||
        this.answers.length != examAnswerCount ||
        this.answers.any((answer) => answer.trim().isEmpty) ||
        this.answers.toSet().length != examAnswerCount ||
        correctIndex < 0 ||
        correctIndex >= this.answers.length ||
        this.sources.length < 2 ||
        this.sources.any((source) => source.trim().isEmpty)) {
      throw ArgumentError('Invalid exam question.');
    }
  }

  /// Restores a validated question from JSON.
  factory ExamQuestion.fromJson(Map<String, Object?> json) {
    final difficultyName = json['difficulty'];
    final reviewName = json['reviewStatus'];
    final correctIndex = json['correctIndex'];
    final difficulty = ExamDifficulty.values.where(
      (value) => value.name == difficultyName,
    );
    final reviewStatus = ContentReviewStatus.values.where(
      (value) => value.name == reviewName,
    );
    if (difficulty.isEmpty || reviewStatus.isEmpty || correctIndex is! int) {
      throw const FormatException('Invalid exam question metadata.');
    }
    return ExamQuestion(
      id: _readString(json, 'id'),
      partId: _readString(json, 'partId'),
      sectionRef: _readString(json, 'sectionRef'),
      text: _readString(json, 'text'),
      answers: readJsonStringArray(json['answers'], 'answers'),
      correctIndex: correctIndex,
      explanation: _readString(json, 'explanation'),
      difficulty: difficulty.first,
      sources: readJsonStringArray(json['sources'], 'sources'),
      reviewStatus: reviewStatus.first,
    );
  }

  /// Stable question identifier.
  final String id;

  /// Course part this question belongs to.
  final String partId;

  /// Section reference used for remediation.
  final String sectionRef;

  /// Question prompt.
  final String text;

  /// Four unique answer choices in source order.
  final List<String> answers;

  /// Correct answer index in [answers].
  final int correctIndex;

  /// Explanation shown after an incorrect answer.
  final String explanation;

  /// Question difficulty.
  final ExamDifficulty difficulty;

  /// At least two supporting sources.
  final List<String> sources;

  /// Editorial approval state.
  final ContentReviewStatus reviewStatus;

  /// Serializes this question for a question-pool asset.
  Map<String, Object?> toJson() => {
    'id': id,
    'partId': partId,
    'sectionRef': sectionRef,
    'text': text,
    'answers': answers,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'difficulty': difficulty.name,
    'sources': sources,
    'reviewStatus': reviewStatus.name,
  };

}

/// Validated question collection for one exam or the final exam.
final class ExamPool {
  /// Creates a pool with at least the minimum course-part question count.
  factory ExamPool({
    required String id,
    required List<ExamQuestion> questions,
  }) {
    if (id.trim().isEmpty ||
        questions.length < examPartMinimumPoolSize ||
        questions.map((question) => question.id).toSet().length !=
            questions.length) {
      throw ArgumentError('Invalid or undersized exam question pool.');
    }
    return ExamPool._(id, List.unmodifiable(questions));
  }

  /// Restores and validates a question pool from JSON.
  factory ExamPool.fromJson(Map<String, Object?> json) {
    final rawQuestions = json['questions'];
    if (rawQuestions is! List) {
      throw const FormatException('Exam pool questions must be a list.');
    }
    return ExamPool(
      id: _readString(json, 'id'),
      questions: rawQuestions
          .map(
            (item) => ExamQuestion.fromJson(readJsonObject(item, 'question')),
          )
          .toList(),
    );
  }
  const ExamPool._(this.id, this.questions);

  /// Stable pool identifier.
  final String id;

  /// Immutable questions in the pool.
  final List<ExamQuestion> questions;

  /// Serializes this pool.
  Map<String, Object?> toJson() => {
    'id': id,
    'questions': questions.map((question) => question.toJson()).toList(),
  };

}

String _readString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid exam question field: $key.');
  }
  return value;
}
