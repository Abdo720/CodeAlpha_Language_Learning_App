// ─────────────────────────────────────────────────────────────────────────────
// lib/features/vocabulary/data/models/word_model.dart
// ─────────────────────────────────────────────────────────────────────────────
import '../../domain/entities/vocabulary_entities.dart';

class WordModel extends WordEntity {
  const WordModel({
    required super.word,
    required super.translation,
    required super.pronunciation,
  });

  factory WordModel.fromJson(Map<String, dynamic> json) => WordModel(
        word: json['word'] as String,
        translation: json['translation'] as String,
        pronunciation: json['pronunciation'] as String,
      );

  Map<String, dynamic> toJson() => {
        'word': word,
        'translation': translation,
        'pronunciation': pronunciation,
      };
}
