import 'package:growcrafter_academy/core/config/exam_config.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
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

/// One immutable exam attempt with shuffled question and answer order.
final class ExamAttempt {
  ExamAttempt._({
    required this.questions,
    required this.startedAtUtc,
    required this.timeLimit,
    required this.attemptNumber,
  });

  /// Questions selected and ordered for this attempt.
  final List<ExamAttemptQuestion> questions;

  /// UTC timestamp supplied by the injected clock.
  final DateTime startedAtUtc;

  /// Wall-clock duration allowed for the attempt.
  final Duration timeLimit;

  /// One-based attempt number used in deterministic RNG fork labels.
  final int attemptNumber;
}

/// A question as presented to the player.
final class ExamAttemptQuestion {
  /// Creates the randomized presentation of a question.
  ExamAttemptQuestion({
    required this.question,
    required List<String> answers,
    required this.correctIndex,
  }) : answers = List.unmodifiable(answers);

  /// Source question.
  final ExamQuestion question;

  /// Shuffled answer choices.
  final List<String> answers;

  /// Correct answer index in the shuffled [answers].
  final int correctIndex;
}

/// Feedback for an incorrectly answered question.
final class ExamIncorrectAnswer {
  /// Creates incorrect-answer feedback.
  const ExamIncorrectAnswer({
    required this.questionId,
    required this.explanation,
    required this.learningLink,
  });

  /// Question identifier.
  final String questionId;

  /// Explanation of the correct answer.
  final String explanation;

  /// Section reference to revisit.
  final String learningLink;
}

/// Immutable result of a submitted exam.
final class ExamResult {
  /// Creates an exam result.
  ExamResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timedOut,
    required List<ExamIncorrectAnswer> incorrectAnswers,
  }) : incorrectAnswers = List.unmodifiable(incorrectAnswers);

  /// Number of correct answers.
  final int correctAnswers;

  /// Number of questions in the attempt.
  final int totalQuestions;

  /// Rounded-down score percentage.
  final int scorePercent;

  /// Whether the passing threshold was reached before timeout.
  final bool passed;

  /// Whether the injected clock reached the time limit.
  final bool timedOut;

  /// Wrong answers and their learning references.
  final List<ExamIncorrectAnswer> incorrectAnswers;
}

/// Creates and evaluates course exams using injected time and seeded randomness.
final class ExamEngine {
  /// Creates an exam engine with explicit deterministic dependencies.
  ExamEngine({
    required SeededRng rng,
    required Clock clock,
    this.questionCount = examPartQuestionCount,
    this.minimumPoolSize = examPartMinimumPoolSize,
    this.timeLimit = const Duration(seconds: examPartTimeLimitSeconds),
    this.passingPercent = examPassingPercent,
  }) : _rng = rng,
       _clock = clock {
    if (questionCount < 3 ||
        questionCount > examFinalQuestionCount ||
        minimumPoolSize < examPartMinimumPoolSize ||
        questionCount > minimumPoolSize ||
        timeLimit <= Duration.zero ||
        passingPercent < 1 ||
        passingPercent > 100) {
      throw ArgumentError('Invalid exam configuration.');
    }
  }

  final SeededRng _rng;
  final Clock _clock;

  /// Number of questions selected for each attempt.
  final int questionCount;

  /// Minimum number of questions required in the supplied pool.
  final int minimumPoolSize;

  /// Wall-clock limit for the attempt.
  final Duration timeLimit;

  /// Percentage required to pass.
  final int passingPercent;

  /// Selects unique approved questions and shuffles their answer order.
  ExamAttempt startAttempt({
    required String partId,
    required ExamPool pool,
    required int attemptNumber,
    Set<String> requiredPartIds = const {},
  }) {
    if (attemptNumber < 1 || pool.questions.length < minimumPoolSize) {
      throw ArgumentError(
        'Invalid attempt number or undersized question pool.',
      );
    }
    if (pool.any(
      (question) => question.reviewStatus != ContentReviewStatus.approved,
    )) {
      throw StateError('Unapproved questions cannot be used in an exam.');
    }
    if (pool.questions.map((question) => question.id).toSet().length !=
        pool.questions.length) {
      throw ArgumentError('Question pool contains duplicate IDs.');
    }
    if (requiredPartIds.isEmpty &&
        pool.questions.any((question) => question.partId != partId)) {
      throw ArgumentError('Question pool contains another course part.');
    }
    if (requiredPartIds.isNotEmpty &&
        (requiredPartIds.length > questionCount ||
            !pool
                .map((question) => question.partId)
                .toSet()
                .containsAll(requiredPartIds))) {
      throw ArgumentError('Question pool does not cover the required parts.');
    }

    final questionRng = _rng.fork('exam/$partId/$attemptNumber/questions');
    final answerRng = _rng.fork('exam/$partId/$attemptNumber/answers');
    final selected = <ExamQuestion>[];
    if (requiredPartIds.isEmpty) {
      selected.addAll(_takeRandom(pool.questions, questionCount, questionRng));
    } else {
      for (final requiredPartId in requiredPartIds.toList()..sort()) {
        final candidates = pool.questions
            .where((question) => question.partId == requiredPartId)
            .toList();
        selected.addAll(_takeRandom(candidates, 1, questionRng));
      }
      final selectedIds = selected.map((question) => question.id).toSet();
      final remaining = pool.questions
          .where((question) => !selectedIds.contains(question.id))
          .toList();
      selected.addAll(
        _takeRandom(remaining, questionCount - selected.length, questionRng),
      );
      _shuffle(selected, questionRng);
    }

    final presented = selected
        .map((question) {
          final answers = List<String>.of(question.answers);
          _shuffle(answers, answerRng);
          return ExamAttemptQuestion(
            question: question,
            answers: answers,
            correctIndex: answers.indexOf(
              question.answers[question.correctIndex],
            ),
          );
        })
        .toList(growable: false);

    return ExamAttempt._(
      questions: List.unmodifiable(presented),
      startedAtUtc: _clock.nowUtc(),
      timeLimit: timeLimit,
      attemptNumber: attemptNumber,
    );
  }

  /// Scores submitted answer indexes; missing or invalid answers count as wrong.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) {
    final deadline = attempt.startedAtUtc.add(attempt.timeLimit);
    final timedOut = !_clock.nowUtc().isBefore(deadline);
    var correct = 0;
    final incorrect = <ExamIncorrectAnswer>[];
    for (final item in attempt.questions) {
      final selected = answersByQuestionId[item.question.id];
      if (!timedOut && selected == item.correctIndex) {
        correct++;
      } else {
        incorrect.add(
          ExamIncorrectAnswer(
            questionId: item.question.id,
            explanation: item.question.explanation,
            learningLink: item.question.sectionRef,
          ),
        );
      }
    }
    final score = (correct * 100 / attempt.questions.length).floor();
    return ExamResult(
      correctAnswers: correct,
      totalQuestions: attempt.questions.length,
      scorePercent: score,
      passed: !timedOut && score >= passingPercent,
      timedOut: timedOut,
      incorrectAnswers: incorrect,
    );
  }
}

/// Dedicated Indoor Basics final exam covering all seven course parts.
final class FinalExamEngine {
  /// Creates the five-minute, eight-question final exam engine.
  FinalExamEngine({required SeededRng rng, required Clock clock})
    : _engine = ExamEngine(
        rng: rng,
        clock: clock,
        questionCount: examFinalQuestionCount,
        minimumPoolSize: examFinalMinimumPoolSize,
        timeLimit: const Duration(seconds: examFinalTimeLimitSeconds),
      );

  final ExamEngine _engine;

  /// Starts an attempt with at least one question from each required part.
  ExamAttempt startAttempt({
    required ExamPool pool,
    required Set<String> requiredPartIds,
    required int attemptNumber,
  }) {
    if (requiredPartIds.length != 7) {
      throw ArgumentError('Final exam must include all seven course parts.');
    }
    final coveredPartIds = pool.questions
        .map((question) => question.partId)
        .toSet();
    if (pool.id != 'indoor_basics_final') {
      throw ArgumentError('Final exam pool has an unexpected ID.');
    }
    if (coveredPartIds.length != 7 ||
        !coveredPartIds.containsAll(requiredPartIds)) {
      throw ArgumentError('Final exam pool must cover all seven course parts.');
    }
    return _engine.startAttempt(
      partId: 'indoor_basics_final',
      pool: pool,
      attemptNumber: attemptNumber,
      requiredPartIds: requiredPartIds,
    );
  }

  /// Scores the final exam with the standard remediation feedback.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) => _engine.submit(
    attempt: attempt,
    answersByQuestionId: answersByQuestionId,
  );
}

String _readString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid exam question field: $key.');
  }
  return value;
}

List<ExamQuestion> _takeRandom(
  List<ExamQuestion> pool,
  int count,
  SeededRng rng,
) {
  final available = List<ExamQuestion>.of(pool);
  final selected = <ExamQuestion>[];
  for (var index = 0; index < count; index++) {
    selected.add(available.removeAt(rng.nextInt(available.length)));
  }
  return selected;
}

void _shuffle<T>(List<T> values, SeededRng rng) {
  for (var index = values.length - 1; index > 0; index--) {
    final other = rng.nextInt(index + 1);
    final value = values[index];
    values[index] = values[other];
    values[other] = value;
  }
}
