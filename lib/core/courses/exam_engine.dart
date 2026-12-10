import 'dart:math';

/// Difficulty level of a course exam question.
enum ExamDifficulty { easy, medium, hard }

/// A validated, sourced question in a course-part pool.
final class ExamQuestion {
  ExamQuestion({
    required this.id,
    required this.partId,
    required this.sectionRef,
    required this.text,
    required List<String> answers,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
  }) : answers = List<String>.unmodifiable(answers) {
    if (id.trim().isEmpty ||
        partId.trim().isEmpty ||
        sectionRef.trim().isEmpty ||
        text.trim().isEmpty ||
        explanation.trim().isEmpty ||
        this.answers.length != 4 ||
        this.answers.any((answer) => answer.trim().isEmpty) ||
        this.answers.toSet().length != 4 ||
        correctIndex < 0 ||
        correctIndex >= this.answers.length) {
      throw ArgumentError('Invalid exam question.');
    }
  }

  final String id;
  final String partId;
  final String sectionRef;
  final String text;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
  final ExamDifficulty difficulty;
}

/// One immutable exam attempt with shuffled question and answer order.
final class ExamAttempt {
  ExamAttempt._({
    required this.questions,
    required this.startedAt,
    required this.timeLimit,
  });

  final List<ExamAttemptQuestion> questions;
  final DateTime startedAt;
  final Duration timeLimit;
}

/// A question as presented to the player.
final class ExamAttemptQuestion {
  ExamAttemptQuestion({
    required this.question,
    required List<String> answers,
    required this.correctIndex,
  }) : answers = List<String>.unmodifiable(answers);

  final ExamQuestion question;
  final List<String> answers;
  final int correctIndex;
}

/// Feedback for an incorrectly answered question.
final class ExamIncorrectAnswer {
  const ExamIncorrectAnswer({
    required this.questionId,
    required this.explanation,
    required this.learningLink,
  });

  final String questionId;
  final String explanation;
  final String learningLink;
}

/// Immutable result of a submitted exam.
final class ExamResult {
  ExamResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timedOut,
    required List<ExamIncorrectAnswer> incorrectAnswers,
  }) : incorrectAnswers = List<ExamIncorrectAnswer>.unmodifiable(
         incorrectAnswers,
       );

  final int correctAnswers;
  final int totalQuestions;
  final int scorePercent;
  final bool passed;
  final bool timedOut;
  final List<ExamIncorrectAnswer> incorrectAnswers;
}

/// Creates and evaluates course exams using an external wall clock.
final class ExamEngine {
  ExamEngine({
    Random? random,
    DateTime Function()? clock,
    this.questionCount = 5,
    this.minimumPoolSize = 15,
    this.allowMixedParts = false,
    this.timeLimit = const Duration(minutes: 3),
    this.passingPercent = 70,
  }) : _random = random ?? Random(),
       _clock = clock ?? DateTime.now {
    if (questionCount < 3 ||
        questionCount > 8 ||
        minimumPoolSize < 15 ||
        questionCount > minimumPoolSize ||
        timeLimit <= Duration.zero ||
        passingPercent < 1 ||
        passingPercent > 100) {
      throw ArgumentError('Invalid exam configuration.');
    }
  }

  final Random _random;
  final DateTime Function() _clock;
  final int questionCount;
  final int minimumPoolSize;
  final bool allowMixedParts;
  final Duration timeLimit;
  final int passingPercent;

  /// Selects unique questions and independently shuffles each answer list.
  ExamAttempt startAttempt({
    required String partId,
    required List<ExamQuestion> pool,
  }) {
    if (pool.length < minimumPoolSize) {
      throw ArgumentError(
        'Question pool requires at least $minimumPoolSize questions.',
      );
    }
    if (!allowMixedParts && pool.any((question) => question.partId != partId)) {
      throw ArgumentError('Question pool contains another course part.');
    }
    if (pool.map((question) => question.id).toSet().length != pool.length) {
      throw ArgumentError('Question pool contains duplicate IDs.');
    }

    final selected = List<ExamQuestion>.of(pool)..shuffle(_random);
    final presented = selected.take(questionCount).map((question) {
      final answers = List<String>.of(question.answers);
      final correctAnswer = answers[question.correctIndex];
      answers.shuffle(_random);
      return ExamAttemptQuestion(
        question: question,
        answers: answers,
        correctIndex: answers.indexOf(correctAnswer),
      );
    }).toList(growable: false);

    return ExamAttempt._(
      questions: List<ExamAttemptQuestion>.unmodifiable(presented),
      startedAt: _clock(),
      timeLimit: timeLimit,
    );
  }

  /// Scores submitted answer indexes; missing/invalid answers count as wrong.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) {
    final timedOut = _clock().difference(attempt.startedAt) >= attempt.timeLimit;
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


/// Dedicated indoor-basics final exam: eight questions from a reviewed,
/// mixed seven-part pool, with a five-minute wall-clock limit.
final class FinalExamEngine {
  FinalExamEngine({Random? random, DateTime Function()? clock})
    : _engine = ExamEngine(
        random: random,
        clock: clock,
        questionCount: 8,
        minimumPoolSize: 30,
        timeLimit: const Duration(minutes: 5),
        passingPercent: 70,
        allowMixedParts: true,
      );

  final ExamEngine _engine;

  /// Starts the final exam after validating coverage of all seven course parts.
  ExamAttempt startAttempt({
    required List<ExamQuestion> pool,
    required Set<String> requiredPartIds,
  }) {
    if (requiredPartIds.length != 7 ||
        !pool.map((question) => question.partId).toSet().containsAll(requiredPartIds)) {
      throw ArgumentError('Final exam pool must cover all seven course parts.');
    }
    return _engine.startAttempt(partId: 'indoor_basics_final', pool: pool);
  }

  /// Scores the final exam with the same feedback format as part exams.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) => _engine.submit(
    attempt: attempt,
    answersByQuestionId: answersByQuestionId,
  );
}
