// ─────────────────────────────────────────────────────────────────────────────
// lib/features/quiz/presentation/bloc/quiz_cubit.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/datasources/quiz_data_source.dart';
import '../../domain/entities/quiz_entities.dart';
import '../../../progress/presentation/bloc/progress_cubit.dart';

part 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  final QuizDataSource _dataSource;
  final ProgressCubit _progressCubit;

  QuizCubit({
    required QuizDataSource dataSource,
    required ProgressCubit progressCubit,
  })  : _dataSource = dataSource,
        _progressCubit = progressCubit,
        super(QuizInitial());

  // ── Load & start quiz ─────────────────────────────────────────────────────

  Future<void> loadQuiz({
    required int levelId,
    required int quizIndex,
    required QuizType type,
  }) async {
    emit(QuizLoading());
    try {
      final progress = _progressCubit.state.progress;
      final quiz = await _dataSource.loadQuiz(
        levelId: levelId,
        quizIndex: quizIndex,
        type: type,
        progress: progress,
      );
      emit(QuizInProgress(
        quiz: quiz,
        currentQuestionIndex: 0,
        selectedAnswerIndex: null,
        answers: const [],
        score: 0,
        showFeedback: false,
      ));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  // ── Answer a question ─────────────────────────────────────────────────────

  void selectAnswer(int answerIndex) {
    final s = state;
    if (s is! QuizInProgress || s.showFeedback) return;

    final question = s.quiz.questions[s.currentQuestionIndex];
    final isCorrect = answerIndex == question.correctIndex;

    emit(s.copyWith(
      selectedAnswerIndex: answerIndex,
      showFeedback: true,
      score: s.score + (isCorrect ? 1 : 0),
    ));
  }

  // ── Advance to next question or finish ────────────────────────────────────

  Future<void> nextQuestion() async {
    final s = state;
    if (s is! QuizInProgress) return;

    final updatedAnswers = [
      ...s.answers,
      s.selectedAnswerIndex == s.quiz.questions[s.currentQuestionIndex].correctIndex,
    ];

    final nextIndex = s.currentQuestionIndex + 1;

    if (nextIndex >= s.quiz.totalQuestions) {
      // Quiz finished — persist result
      await _progressCubit.recordQuizResult(
        levelId: s.quiz.levelId,
        quizIndex: s.quiz.quizIndex,
        type: s.quiz.type,
        score: s.score,
        total: s.quiz.totalQuestions,
      );

      emit(QuizCompleted(
        quiz: s.quiz,
        score: s.score,
        total: s.quiz.totalQuestions,
        answers: updatedAnswers,
      ));
    } else {
      emit(s.copyWith(
        currentQuestionIndex: nextIndex,
        selectedAnswerIndex: null,
        showFeedback: false,
        answers: updatedAnswers,
      ));
    }
  }

  // ── Restart same quiz ─────────────────────────────────────────────────────

  Future<void> restartQuiz() async {
    final s = state;
    if (s is QuizCompleted) {
      await loadQuiz(
        levelId: s.quiz.levelId,
        quizIndex: s.quiz.quizIndex,
        type: s.quiz.type,
      );
    }
  }

  // ── Load level's quizzes (for the level detail screen) ────────────────────

  Future<void> loadLevelQuizzes(int levelId) async {
    emit(QuizLoading());
    try {
      final progress = _progressCubit.state.progress;
      final mini  = await _dataSource.loadMiniQuizzes(levelId, progress);
      final final_ = await _dataSource.loadFinalQuizzes(levelId, progress);
      emit(QuizListLoaded(levelId: levelId, miniQuizzes: mini, finalQuizzes: final_));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }
}
