// ─────────────────────────────────────────────────────────────────────────────
// lib/features/vocabulary/data/datasources/local_data_source.dart
//
// Responsible for:
//   • loading word + quiz JSON from Flutter assets
//   • persisting / restoring progress via SharedPreferences
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../quiz/data/models/quiz_models.dart';
import '../../../quiz/domain/entities/quiz_entities.dart';
import '../models/word_model.dart';
import '../../../progress/domain/entities/progress_entity.dart';

// ── keys used by SharedPreferences ───────────────────────────────────────────
const _kWordProgress   = 'word_progress';      // json map  {levelId: index}
const _kQuizScores     = 'quiz_scores';        // json map  {key: score}
const _kCompletedQuizzes = 'completed_quizzes';// json list [key, ...]

class LocalDataSource {
  final SharedPreferences _prefs;

  LocalDataSource(this._prefs);

  // ── Words ─────────────────────────────────────────────────────────────────

  /// Loads 100 words for [levelId] from assets/data/levelN_words.json
  Future<List<WordModel>> loadWords(int levelId) async {
    final raw = await rootBundle
        .loadString('assets/data/level${levelId}_words.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => WordModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Quizzes ───────────────────────────────────────────────────────────────

  /// Loads mini quizzes for [levelId].
  /// Unlock state is computed from the current progress passed in.
  Future<List<QuizModel>> loadMiniQuizzes(
    int levelId,
    ProgressEntity progress,
  ) async {
    final raw = await rootBundle
        .loadString('assets/data/level${levelId}_mini_quizzes.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) {
      final map = e as Map<String, dynamic>;
      final idx = map['quizIndex'] as int;
      return QuizModel.fromJson(
        json: map,
        levelId: levelId,
        type: QuizType.mini,
        isUnlocked: progress.isMiniQuizUnlocked(levelId, idx),
      );
    }).toList();
  }

  /// Loads the 3 final quizzes for [levelId].
  Future<List<QuizModel>> loadFinalQuizzes(
    int levelId,
    ProgressEntity progress,
  ) async {
    final raw = await rootBundle
        .loadString('assets/data/level${levelId}_final_quizzes.json');
    final list = jsonDecode(raw) as List<dynamic>;
    final unlocked = progress.areFinalQuizzesUnlocked(levelId);
    return list.map((e) {
      final map = e as Map<String, dynamic>;
      return QuizModel.fromJson(
        json: map,
        levelId: levelId,
        type: QuizType.finalQuiz,
        isUnlocked: unlocked,
      );
    }).toList();
  }

  // ── Progress persistence ──────────────────────────────────────────────────

  /// Read progress from SharedPreferences.
  ProgressEntity loadProgress() {
    final wpRaw = _prefs.getString(_kWordProgress);
    final qsRaw  = _prefs.getString(_kQuizScores);
    final cqRaw  = _prefs.getStringList(_kCompletedQuizzes);

    final Map<int, int> wordProgress = {};
    if (wpRaw != null) {
      final decoded = jsonDecode(wpRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) => wordProgress[int.parse(k)] = v as int);
    }

    final Map<String, int> quizScores = {};
    if (qsRaw != null) {
      final decoded = jsonDecode(qsRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) => quizScores[k] = v as int);
    }

    final Set<String> completedQuizzes = (cqRaw ?? []).toSet();

    return ProgressEntity(
      wordProgress: wordProgress,
      quizScores: quizScores,
      completedQuizzes: completedQuizzes,
    );
  }

  /// Persist progress to SharedPreferences.
  Future<void> saveProgress(ProgressEntity progress) async {
    // Encode Map<int,int> → Map<String,int> for JSON
    final wpEncoded = {
      for (final e in progress.wordProgress.entries)
        e.key.toString(): e.value,
    };
    await _prefs.setString(_kWordProgress, jsonEncode(wpEncoded));
    await _prefs.setString(_kQuizScores,   jsonEncode(progress.quizScores));
    await _prefs.setStringList(
        _kCompletedQuizzes, progress.completedQuizzes.toList());
  }

  /// Clear all saved progress (reset).
  Future<void> clearProgress() async {
    await _prefs.remove(_kWordProgress);
    await _prefs.remove(_kQuizScores);
    await _prefs.remove(_kCompletedQuizzes);
  }
}
