// ─────────────────────────────────────────────
// lib/features/vocabulary/domain/entities/word_entity.dart
// ─────────────────────────────────────────────
import 'package:equatable/equatable.dart';

class WordEntity extends Equatable {
  final String word;
  final String translation;
  final String pronunciation;

  const WordEntity({
    required this.word,
    required this.translation,
    required this.pronunciation,
  });

  @override
  List<Object?> get props => [word, translation, pronunciation];
}

// ─────────────────────────────────────────────
// lib/features/vocabulary/domain/entities/level_entity.dart
// ─────────────────────────────────────────────

class LevelEntity extends Equatable {
  final int id;
  final String title;
  final String subtitle;
  final List<WordEntity> words;
  final bool isUnlocked;
  final bool isCompleted;
  final int currentWordIndex;

  const LevelEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.words,
    required this.isUnlocked,
    required this.isCompleted,
    required this.currentWordIndex,
  });

  int get totalWords => words.length;
  int get wordsPerBatch => 20;
  int get totalBatches => (totalWords / wordsPerBatch).ceil();
  double get progressPercent => totalWords == 0 ? 0 : currentWordIndex / totalWords;

  LevelEntity copyWith({
    bool? isUnlocked,
    bool? isCompleted,
    int? currentWordIndex,
  }) {
    return LevelEntity(
      id: id,
      title: title,
      subtitle: subtitle,
      words: words,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      currentWordIndex: currentWordIndex ?? this.currentWordIndex,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, subtitle, isUnlocked, isCompleted, currentWordIndex];
}
