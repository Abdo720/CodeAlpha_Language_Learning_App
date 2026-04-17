import 'package:equatable/equatable.dart';

/// Persisted progress for the entire app.
class ProgressEntity extends Equatable {
  /// levelId → wordIndex reached (0-based, exclusive upper bound)
  final Map<int, int> wordProgress;

  /// "levelId-quizIndex-type" (type: mini|final) → best score
  final Map<String, int> quizScores;

  /// Set of quiz keys that have been completed (passed)
  final Set<String> completedQuizzes;

  const ProgressEntity({
    required this.wordProgress,
    required this.quizScores,
    required this.completedQuizzes,
  });

  factory ProgressEntity.empty() => const ProgressEntity(
        wordProgress: {},
        quizScores: {},
        completedQuizzes: {},
      );

  // ── helpers ──────────────────────────────────────────────────────────────

  int wordIndexForLevel(int levelId) => wordProgress[levelId] ?? 0;

  bool isMiniQuizUnlocked(int levelId, int quizIndex) {
    // mini quiz N unlocks after (quizIndex+1)*20 words reached
    final needed = (quizIndex + 1) * 20;
    return wordIndexForLevel(levelId) >= needed;
  }

  bool areFinalQuizzesUnlocked(int levelId, {int totalWords = 100}) =>
      wordIndexForLevel(levelId) >= totalWords;

  bool isQuizCompleted(int levelId, int quizIndex, String type) =>
      completedQuizzes.contains('$levelId-$quizIndex-$type');

  int? bestScore(int levelId, int quizIndex, String type) =>
      quizScores['$levelId-$quizIndex-$type'];

  // ── mutations (return new instance) ──────────────────────────────────────

  ProgressEntity updateWordProgress(int levelId, int newIndex) {
    final updated = Map<int, int>.from(wordProgress);
    final current = updated[levelId] ?? 0;
    if (newIndex > current) updated[levelId] = newIndex;
    return ProgressEntity(
      wordProgress: updated,
      quizScores: quizScores,
      completedQuizzes: completedQuizzes,
    );
  }

  ProgressEntity recordQuizResult({
    required int levelId,
    required int quizIndex,
    required String type,
    required int score,
    required bool passed,
  }) {
    final key = '$levelId-$quizIndex-$type';
    final updatedScores = Map<String, int>.from(quizScores);
    final updatedCompleted = Set<String>.from(completedQuizzes);

    final prev = updatedScores[key] ?? 0;
    if (score > prev) updatedScores[key] = score;
    if (passed) updatedCompleted.add(key);

    return ProgressEntity(
      wordProgress: wordProgress,
      quizScores: updatedScores,
      completedQuizzes: updatedCompleted,
    );
  }

  // ── stats ─────────────────────────────────────────────────────────────────

  int totalWordsLearned(int wordsPerLevel) =>
      wordProgress.values.fold(0, (a, b) => a + b);

  int completedLevelsCount(int wordsPerLevel) =>
      wordProgress.entries
          .where((e) => e.value >= wordsPerLevel)
          .length;

  @override
  List<Object?> get props =>
      [wordProgress, quizScores, completedQuizzes];
}
