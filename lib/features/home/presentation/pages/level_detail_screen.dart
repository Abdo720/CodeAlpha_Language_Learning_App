// ─────────────────────────────────────────────────────────────────────────────
// lib/features/home/presentation/pages/level_detail_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../progress/presentation/bloc/progress_cubit.dart';
import '../../../quiz/domain/entities/quiz_entities.dart';
import '../../../quiz/presentation/bloc/quiz_cubit.dart';
import '../../../quiz/presentation/pages/quiz_screen.dart';

class LevelDetailScreen extends StatefulWidget {
  final int levelId;
  const LevelDetailScreen({super.key, required this.levelId});

  @override
  State<LevelDetailScreen> createState() => _LevelDetailScreenState();
}

class _LevelDetailScreenState extends State<LevelDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<QuizCubit>().loadLevelQuizzes(widget.levelId);
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.levelColor(widget.levelId);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar ────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.3), AppColors.background],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 56, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppBadge(
                          label: AppStrings.levelTitle(widget.levelId),
                          color: color,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${AppStrings.level} ${widget.levelId}',
                          style: AppTextStyles.displayMedium,
                        ),
                        const SizedBox(height: 4),
                        _ProgressSummary(levelId: widget.levelId, color: color),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Start learning button
                BlocBuilder<ProgressCubit, ProgressState>(
                  builder: (context, ps) {
                    final done = ps.progress.wordIndexForLevel(widget.levelId);
                    final label = done == 0
                        ? 'Start Learning'
                        : done >= 100
                            ? 'Review Words'
                            : 'Continue Learning';
                    return AppButton(
                      label: label,
                      icon: const Icon(Icons.menu_book_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        '/vocabulary',
                        arguments: widget.levelId,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),

                // Mini quizzes section
                Text('Mini Quizzes',
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Complete every 20 words to unlock',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 14),
                _MiniQuizzesList(levelId: widget.levelId),

                const SizedBox(height: 28),

                // Final quizzes section
                Text('Final Quizzes',
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Unlocks after completing all 100 words',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 14),
                _FinalQuizzesList(levelId: widget.levelId),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Progress summary row ──────────────────────────────────────────────────

class _ProgressSummary extends StatelessWidget {
  final int levelId;
  final Color color;
  const _ProgressSummary({required this.levelId, required this.color});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressCubit, ProgressState>(
      builder: (context, state) {
        final done = state.progress.wordIndexForLevel(levelId);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            AppProgressBar(value: done / 100, color: color, height: 5),
            const SizedBox(height: 4),
            Text('$done / 100 words', style: AppTextStyles.bodySmall),
          ],
        );
      },
    );
  }
}

// ── Mini quizzes list ─────────────────────────────────────────────────────

class _MiniQuizzesList extends StatelessWidget {
  final int levelId;
  const _MiniQuizzesList({required this.levelId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        if (state is QuizLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (state is! QuizListLoaded) return const SizedBox();

        return Column(
          children: List.generate(
            state.miniQuizzes.length,
            (i) => _QuizTile(
              quiz: state.miniQuizzes[i],
              batchLabel: 'Words ${i * 20 + 1}–${(i + 1) * 20}',
            ).animate().fadeIn(delay: (60 * i).ms),
          ),
        );
      },
    );
  }
}

// ── Final quizzes list ────────────────────────────────────────────────────

class _FinalQuizzesList extends StatelessWidget {
  final int levelId;
  const _FinalQuizzesList({required this.levelId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        if (state is! QuizListLoaded) return const SizedBox();
        return Column(
          children: List.generate(
            state.finalQuizzes.length,
            (i) => _QuizTile(
              quiz: state.finalQuizzes[i],
              batchLabel: 'Final Quiz ${i + 1}',
              isFinal: true,
            ).animate().fadeIn(delay: (60 * i).ms),
          ),
        );
      },
    );
  }
}

// ── Single quiz tile ──────────────────────────────────────────────────────

class _QuizTile extends StatelessWidget {
  final QuizEntity quiz;
  final String batchLabel;
  final bool isFinal;
  const _QuizTile({
    required this.quiz,
    required this.batchLabel,
    this.isFinal = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isFinal ? AppColors.warning : AppColors.primary;
    final isLocked = !quiz.isUnlocked;

    return GestureDetector(
      onTap: isLocked
          ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isLocked
                      ? AppStrings.completeLevelToUnlock
                      : 'Quiz locked'),
                  backgroundColor: AppColors.surface,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              )
          : () => Navigator.pushNamed(
                context,
                '/quiz',
                arguments: QuizRouteArgs(
                  levelId: quiz.levelId,
                  quizIndex: quiz.quizIndex,
                  type: quiz.type,
                ),
              ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isLocked
                ? AppColors.surfaceLight
                : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isLocked
                    ? AppColors.locked.withOpacity(0.1)
                    : color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isLocked
                    ? Icons.lock_rounded
                    : isFinal
                        ? Icons.emoji_events_rounded
                        : Icons.quiz_rounded,
                color: isLocked ? AppColors.locked : color,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batchLabel,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isLocked
                          ? AppColors.textHint
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isLocked
                        ? (isFinal
                            ? AppStrings.completeLevelToUnlock
                            : 'Learn the words first')
                        : '${quiz.totalQuestions} questions',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            if (quiz.isCompleted)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 20)
            else if (!isLocked)
              Icon(Icons.arrow_forward_ios_rounded,
                  color: AppColors.textHint, size: 16),
          ],
        ),
      ),
    );
  }
}



