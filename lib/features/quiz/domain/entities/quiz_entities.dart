import 'package:equatable/equatable.dart';

// ── Single question ────────────────────────────────────────────────────────

class QuizQuestionEntity extends Equatable {
  final String question;
  final List<String> options;
  final int correctIndex; // 0-based

  const QuizQuestionEntity({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  @override
  List<Object?> get props => [question, options, correctIndex];
}

// ── A quiz (mini or final) ─────────────────────────────────────────────────

enum QuizType { mini, finalQuiz }

class QuizEntity extends Equatable {
  final int levelId;
  final int quizIndex;       // 0-based position within the level
  final String title;
  final QuizType type;
  final List<QuizQuestionEntity> questions;
  final bool isUnlocked;
  final bool isCompleted;
  final int? bestScore;      // out of questions.length

  const QuizEntity({
    required this.levelId,
    required this.quizIndex,
    required this.title,
    required this.type,
    required this.questions,
    required this.isUnlocked,
    this.isCompleted = false,
    this.bestScore,
  });

  int get totalQuestions => questions.length;

  QuizEntity copyWith({
    bool? isUnlocked,
    bool? isCompleted,
    int? bestScore,
  }) =>
      QuizEntity(
        levelId: levelId,
        quizIndex: quizIndex,
        title: title,
        type: type,
        questions: questions,
        isUnlocked: isUnlocked ?? this.isUnlocked,
        isCompleted: isCompleted ?? this.isCompleted,
        bestScore: bestScore ?? this.bestScore,
      );

  @override
  List<Object?> get props =>
      [levelId, quizIndex, type, isUnlocked, isCompleted, bestScore];
}

// ── Result of a completed quiz session ────────────────────────────────────

class QuizResultEntity extends Equatable {
  final int levelId;
  final int quizIndex;
  final QuizType type;
  final int score;
  final int total;
  final List<bool> answers; // per-question correctness

  const QuizResultEntity({
    required this.levelId,
    required this.quizIndex,
    required this.type,
    required this.score,
    required this.total,
    required this.answers,
  });

  double get percentage => total == 0 ? 0 : score / total;
  bool get passed => percentage >= 0.6;

  @override
  List<Object?> get props =>
      [levelId, quizIndex, type, score, total, answers];
}
