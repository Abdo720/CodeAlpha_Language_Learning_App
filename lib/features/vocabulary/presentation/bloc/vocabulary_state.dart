// ─────────────────────────────────────────────────────────────────────────────
// lib/features/vocabulary/presentation/bloc/vocabulary_state.dart
// ─────────────────────────────────────────────────────────────────────────────
part of 'vocabulary_cubit.dart';

abstract class VocabularyState extends Equatable {
  const VocabularyState();
  @override
  List<Object?> get props => [];
}

class VocabularyInitial extends VocabularyState {}

class VocabularyLoading extends VocabularyState {}

class VocabularyError extends VocabularyState {
  final String message;
  const VocabularyError(this.message);
  @override
  List<Object?> get props => [message];
}

class VocabularyLoaded extends VocabularyState {
  final int levelId;
  final List<WordEntity> words;
  final int currentIndex;
  final bool isFlipped;
  final bool batchCompleted;   // just finished a batch of 20 → show mini quiz
  final int? completedBatchIndex; // which mini quiz to show
  final bool levelCompleted;   // all 100 words done

  const VocabularyLoaded({
    required this.levelId,
    required this.words,
    required this.currentIndex,
    required this.isFlipped,
    this.batchCompleted = false,
    this.completedBatchIndex,
    this.levelCompleted = false,
  });

  WordEntity get currentWord => words[currentIndex];
  int get totalWords => words.length;
  double get progress => totalWords == 0 ? 0 : (currentIndex + 1) / totalWords;

  // Which batch (0-based) the current word belongs to
  int get currentBatch => currentIndex ~/ VocabularyCubit.wordsPerBatch;

  VocabularyLoaded copyWith({
    int? currentIndex,
    bool? isFlipped,
    bool? batchCompleted,
    int? completedBatchIndex,
    bool? levelCompleted,
  }) =>
      VocabularyLoaded(
        levelId: levelId,
        words: words,
        currentIndex: currentIndex ?? this.currentIndex,
        isFlipped: isFlipped ?? this.isFlipped,
        batchCompleted: batchCompleted ?? this.batchCompleted,
        completedBatchIndex: completedBatchIndex ?? this.completedBatchIndex,
        levelCompleted: levelCompleted ?? this.levelCompleted,
      );

  @override
  List<Object?> get props => [
        levelId,
        currentIndex,
        isFlipped,
        batchCompleted,
        completedBatchIndex,
        levelCompleted,
      ];
}
