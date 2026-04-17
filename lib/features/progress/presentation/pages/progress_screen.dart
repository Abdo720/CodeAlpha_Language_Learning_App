// ─────────────────────────────────────────────────────────────────────────────
// lib/features/progress/presentation/pages/progress_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../bloc/progress_cubit.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.progressTitle,
            style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _confirmReset(context),
            tooltip: 'Reset progress',
          ),
        ],
      ),
      body: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) {
          final p = state.progress;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Overview cards ───────────────────────────────────────
                _OverviewGrid(progress: p)
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),

                const SizedBox(height: 28),
                Text('Level Progress', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 16),

                // ── Per-level progress ────────────────────────────────────
                ...List.generate(5, (i) {
                  final lvl = i + 1;
                  final done = p.wordIndexForLevel(lvl);
                  final color = AppColors.levelColor(lvl);
                  return _LevelProgressCard(
                    levelId: lvl,
                    wordsDone: done,
                    color: color,
                    completedQuizzes: p.completedQuizzes
                        .where((k) => k.startsWith('$lvl-'))
                        .length,
                  )
                      .animate()
                      .fadeIn(delay: (80 * i).ms, duration: 400.ms)
                      .slideY(begin: 0.15, end: 0);
                }),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Progress?'),
        content: Text(
          'This will delete ALL your progress. This cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor: AppColors.error),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ProgressCubit>().resetProgress();
    }
  }
}

// ── Overview grid ─────────────────────────────────────────────────────────

class _OverviewGrid extends StatelessWidget {
  final dynamic progress;
  const _OverviewGrid({required this.progress});

  @override
  Widget build(BuildContext context) {
    final totalWords = progress.totalWordsLearned(100);
    final levels = progress.completedLevelsCount(100);
    final quizzes = progress.completedQuizzes.length;
    final overallPct =
        (totalWords / 500.0).clamp(0.0, 1.0); // 5 levels × 100

    return Column(
      children: [
        // Big overall progress circle
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: overallPct,
                      strokeWidth: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                    Text(
                      '${(overallPct * 100).toInt()}%',
                      style: AppTextStyles.titleMedium
                          .copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Overall Progress',
                        style: AppTextStyles.titleLarge
                            .copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      '$totalWords / 500 words learned',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                value: '$levels',
                label: 'Levels\nCompleted',
                icon: Icons.stars_rounded,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                value: '$quizzes',
                label: 'Quizzes\nPassed',
                icon: Icons.quiz_rounded,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: AppTextStyles.headlineLarge.copyWith(color: color)),
              Text(label,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Level progress card ────────────────────────────────────────────────────

class _LevelProgressCard extends StatelessWidget {
  final int levelId;
  final int wordsDone;
  final Color color;
  final int completedQuizzes;
  const _LevelProgressCard({
    required this.levelId,
    required this.wordsDone,
    required this.color,
    required this.completedQuizzes,
  });

  @override
  Widget build(BuildContext context) {
    final isStarted = wordsDone > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isStarted
                ? color.withOpacity(0.25)
                : AppColors.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isStarted
                      ? color.withOpacity(0.12)
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isStarted ? Icons.school_rounded : Icons.lock_outline_rounded,
                  color: isStarted ? color : AppColors.textHint,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${AppStrings.level} $levelId — ${AppStrings.levelTitle(levelId)}',
                  style: AppTextStyles.titleMedium,
                ),
              ),
              Text(
                '$wordsDone/100',
                style:
                    AppTextStyles.bodySmall.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(value: wordsDone / 100, color: color, height: 5),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.quiz_rounded, size: 14, color: AppColors.textHint),
              const SizedBox(width: 4),
              Text(
                '$completedQuizzes quizzes completed',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
