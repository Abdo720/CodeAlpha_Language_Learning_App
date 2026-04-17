// ─────────────────────────────────────────────────────────────────────────────
// lib/features/quiz/data/datasources/quiz_data_source.dart
// ─────────────────────────────────────────────────────────────────────────────
import '../../../vocabulary/data/datasources/local_data_source.dart';
import '../../../progress/domain/entities/progress_entity.dart';
import '../models/quiz_models.dart';
import '../../domain/entities/quiz_entities.dart';

class QuizDataSource {
  final LocalDataSource _localDataSource;

  QuizDataSource(this._localDataSource);

  Future<QuizModel> loadQuiz({
    required int levelId,
    required int quizIndex,
    required QuizType type,
    required ProgressEntity progress,
  }) async {
    final list = type == QuizType.mini
        ? await _localDataSource.loadMiniQuizzes(levelId, progress)
        : await _localDataSource.loadFinalQuizzes(levelId, progress);

    return list.firstWhere(
      (q) => q.quizIndex == quizIndex,
      orElse: () => throw Exception(
          'Quiz not found: level=$levelId idx=$quizIndex type=$type'),
    );
  }

  Future<List<QuizModel>> loadMiniQuizzes(
          int levelId, ProgressEntity progress) =>
      _localDataSource.loadMiniQuizzes(levelId, progress);

  Future<List<QuizModel>> loadFinalQuizzes(
          int levelId, ProgressEntity progress) =>
      _localDataSource.loadFinalQuizzes(levelId, progress);
}
