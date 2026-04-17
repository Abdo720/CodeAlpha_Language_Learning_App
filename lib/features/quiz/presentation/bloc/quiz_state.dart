// ─────────────────────────────────────────────────────────────────────────────
// lib/features/quiz/presentation/bloc/quiz_state.dart
// ─────────────────────────────────────────────────────────────────────────────
part of 'quiz_cubit.dart';

abstract class QuizState extends Equatable {
  const QuizState();
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}
class QuizLoading extends QuizState {}

class QuizError extends QuizState {
  final String message;
  const QuizError(this.message);
  @override
  List<Object?> get props => [message];
}

// In-progress single quiz session
class QuizInProgress extends QuizState {
  final QuizEntity quiz;
  final int currentQuestionIndex;
  final int? selectedAnswerIndex;
  final List<bool> answers; // history
  final int score;
  final bool showFeedback;

  const QuizInProgress({
    required this.quiz,
    required this.currentQuestionIndex,
    required this.selectedAnswerIndex,
    required this.answers,
    required this.score,
    required this.showFeedback,
  });

  QuizQuestionEntity get currentQuestion =>
      quiz.questions[currentQuestionIndex];
  int get totalQuestions => quiz.totalQuestions;

  bool? get lastAnswerCorrect {
    if (!showFeedback || selectedAnswerIndex == null) return null;
    return selectedAnswerIndex == currentQuestion.correctIndex;
  }

  QuizInProgress copyWith({
    int? currentQuestionIndex,
    int? selectedAnswerIndex,
    List<bool>? answers,
    int? score,
    bool? showFeedback,
  }) =>
      QuizInProgress(
        quiz: quiz,
        currentQuestionIndex:
            currentQuestionIndex ?? this.currentQuestionIndex,
        selectedAnswerIndex: selectedAnswerIndex ?? this.selectedAnswerIndex,
        answers: answers ?? this.answers,
        score: score ?? this.score,
        showFeedback: showFeedback ?? this.showFeedback,
      );

  @override
  List<Object?> get props => [
        quiz,
        currentQuestionIndex,
        selectedAnswerIndex,
        answers,
        score,
        showFeedback,
      ];
}

// Finished quiz session
class QuizCompleted extends QuizState {
  final QuizEntity quiz;
  final int score;
  final int total;
  final List<bool> answers;

  const QuizCompleted({
    required this.quiz,
    required this.score,
    required this.total,
    required this.answers,
  });

  double get percentage => total == 0 ? 0 : score / total;
  bool get passed => percentage >= 0.6;

  @override
  List<Object?> get props => [quiz, score, total, answers];
}

// List of quizzes for a level (for level detail screen)
class QuizListLoaded extends QuizState {
  final int levelId;
  final List<QuizEntity> miniQuizzes;
  final List<QuizEntity> finalQuizzes;

  const QuizListLoaded({
    required this.levelId,
    required this.miniQuizzes,
    required this.finalQuizzes,
  });

  @override
  List<Object?> get props => [levelId, miniQuizzes, finalQuizzes];
}
