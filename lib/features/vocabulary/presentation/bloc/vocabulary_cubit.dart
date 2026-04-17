// ─────────────────────────────────────────────────────────────────────────────
// lib/features/vocabulary/presentation/bloc/vocabulary_cubit.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/datasources/local_data_source.dart';
import '../../domain/entities/vocabulary_entities.dart';
import '../../../progress/domain/entities/progress_entity.dart';
import '../../../progress/presentation/bloc/progress_cubit.dart';

part 'vocabulary_state.dart';

class VocabularyCubit extends Cubit<VocabularyState> {
  final LocalDataSource _dataSource;
  final ProgressCubit _progressCubit;

  static const int wordsPerBatch = 20;

  VocabularyCubit({
    required LocalDataSource dataSource,
    required ProgressCubit progressCubit,
  })  : _dataSource = dataSource,
        _progressCubit = progressCubit,
        super(VocabularyInitial());

  // ── Load a level ──────────────────────────────────────────────────────────

  Future<void> loadLevel(int levelId) async {
    emit(VocabularyLoading());
    try {
      final progress = _progressCubit.state.progress;
      final words = await _dataSource.loadWords(levelId);
      final savedIndex = progress.wordIndexForLevel(levelId);

      emit(VocabularyLoaded(
        levelId: levelId,
        words: words,
        currentIndex: savedIndex.clamp(0, words.length - 1),
        isFlipped: false,
      ));
    } catch (e) {
      emit(VocabularyError(e.toString()));
    }
  }

  // ── Navigation ────────────────────────────────────────────────────────────

  void flipCard() {
    final s = state;
    if (s is VocabularyLoaded) {
      emit(s.copyWith(isFlipped: !s.isFlipped));
    }
  }

  /// Move to the next word. Returns true if we crossed a batch boundary
  /// (i.e. the user should be redirected to a mini quiz).
  bool nextWord() {
    final s = state;
    if (s is! VocabularyLoaded) return false;

    final nextIndex = s.currentIndex + 1;

    // Save progress
    _progressCubit.updateWordProgress(s.levelId, nextIndex);

    // Check if we just finished a batch of 20
    if (nextIndex % wordsPerBatch == 0 && nextIndex <= s.words.length) {
      // Emit updated state before triggering quiz
      final done = nextIndex >= s.words.length;
      emit(s.copyWith(
        currentIndex: nextIndex.clamp(0, s.words.length - 1),
        isFlipped: false,
        levelCompleted: done,
        batchCompleted: !done,
        completedBatchIndex: (nextIndex ~/ wordsPerBatch) - 1,
      ));
      return true; // signal: show mini-quiz
    }

    emit(s.copyWith(
      currentIndex: nextIndex.clamp(0, s.words.length - 1),
      isFlipped: false,
      batchCompleted: false,
      levelCompleted: false,
    ));
    return false;
  }

  void previousWord() {
    final s = state;
    if (s is VocabularyLoaded && s.currentIndex > 0) {
      emit(s.copyWith(
        currentIndex: s.currentIndex - 1,
        isFlipped: false,
        batchCompleted: false,
        levelCompleted: false,
      ));
    }
  }

  void clearFlags() {
    final s = state;
    if (s is VocabularyLoaded) {
      emit(s.copyWith(batchCompleted: false, levelCompleted: false));
    }
  }

  // ── Resume after a mini quiz ──────────────────────────────────────────────
  void resumeAfterQuiz() {
    final s = state;
    if (s is VocabularyLoaded) {
      emit(s.copyWith(batchCompleted: false, levelCompleted: false));
    }
  }
}
