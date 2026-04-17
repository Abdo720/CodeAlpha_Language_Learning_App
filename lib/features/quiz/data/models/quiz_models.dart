// ─────────────────────────────────────────────────────────────────────────────
// lib/features/quiz/data/models/quiz_models.dart
// ─────────────────────────────────────────────────────────────────────────────
import '../../domain/entities/quiz_entities.dart';

/// Model for a single question.
/// Handles both key-name variants used in the JSON data:
///   – mini quizzes  : "question" / "choices"  / "correct"  (0-based)
///   – final quizzes : "question" / "options"   / "correct"  (0-based)
class QuizQuestionModel extends QuizQuestionEntity {
  const QuizQuestionModel({
    required super.question,
    required super.options,
    required super.correctIndex,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    final opts = (json['choices'] ?? json['options']) as List<dynamic>;
    return QuizQuestionModel(
      question: json['question'] as String,
      options: opts.map((e) => e.toString()).toList(),
      correctIndex: json['correct'] as int,
    );
  }
}

/// Model for a whole quiz (mini or final).
class QuizModel extends QuizEntity {
  const QuizModel({
    required super.levelId,
    required super.quizIndex,
    required super.title,
    required super.type,
    required super.questions,
    required super.isUnlocked,
    super.isCompleted,
    super.bestScore,
  });

  /// Build from the JSON array element.
  /// [type] and [levelId] are supplied externally.
  factory QuizModel.fromJson({
    required Map<String, dynamic> json,
    required int levelId,
    required QuizType type,
    required bool isUnlocked,
  }) {
    final rawQuestions = json['questions'] as List<dynamic>;
    return QuizModel(
      levelId: levelId,
      quizIndex: json['quizIndex'] as int,
      title: (json['title'] as String?) ??
          '${type == QuizType.mini ? 'Mini' : 'Final'} Quiz ${(json['quizIndex'] as int) + 1}',
      type: type,
      questions: rawQuestions
          .map((q) => QuizQuestionModel.fromJson(q as Map<String, dynamic>))
          .toList(),
      isUnlocked: isUnlocked,
    );
  }
}
