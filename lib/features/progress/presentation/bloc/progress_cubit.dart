// ─────────────────────────────────────────────────────────────────────────────
// lib/features/progress/presentation/bloc/progress_cubit.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/progress_entity.dart';
import '../../../vocabulary/data/datasources/local_data_source.dart';
import '../../../quiz/domain/entities/quiz_entities.dart';

part 'progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  final LocalDataSource _dataSource;

  ProgressCubit({required LocalDataSource dataSource})
      : _dataSource = dataSource,
        super(ProgressState(progress: ProgressEntity.empty()));

  // ── Initialise from storage ───────────────────────────────────────────────

  void loadProgress() {
    final saved = _dataSource.loadProgress();
    emit(ProgressState(progress: saved));
  }

  // ── Word progress ─────────────────────────────────────────────────────────

  Future<void> updateWordProgress(int levelId, int newIndex) async {
    final updated = state.progress.updateWordProgress(levelId, newIndex);
    await _dataSource.saveProgress(updated);
    emit(ProgressState(progress: updated));
  }

  // ── Quiz result ───────────────────────────────────────────────────────────

  Future<void> recordQuizResult({
    required int levelId,
    required int quizIndex,
    required QuizType type,
    required int score,
    required int total,
  }) async {
    final typeStr = type == QuizType.mini ? 'mini' : 'final';
    final passed = score / total >= 0.6;
    final updated = state.progress.recordQuizResult(
      levelId: levelId,
      quizIndex: quizIndex,
      type: typeStr,
      score: score,
      passed: passed,
    );
    await _dataSource.saveProgress(updated);
    emit(ProgressState(progress: updated));
  }

  // ── Reset ─────────────────────────────────────────────────────────────────

  Future<void> resetProgress() async {
    await _dataSource.clearProgress();
    emit(ProgressState(progress: ProgressEntity.empty()));
  }
}
