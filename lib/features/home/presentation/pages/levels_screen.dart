// ─────────────────────────────────────────────────────────────────────────────
// lib/features/home/presentation/pages/levels_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../progress/presentation/bloc/progress_cubit.dart';

// Config for the 5 levels (only 3 have data, but architecture is scalable)
const _levelConfigs = [
  _LevelConfig(id: 1, emoji: '🌱', subtitle: 'Basic words & greetings', hasData: true),
  _LevelConfig(id: 2, emoji: '🌿', subtitle: 'Adverbs, adjectives & actions', hasData: true),
  _LevelConfig(id: 3, emoji: '🌳', subtitle: 'Connectors & advanced verbs', hasData: true),
  _LevelConfig(id: 4, emoji: '🔥', subtitle: 'Idioms & complex phrases', hasData: false),
  _LevelConfig(id: 5, emoji: '💎', subtitle: 'Mastery & fluency', hasData: false),
];

class _LevelConfig {
  final int id;
  final String emoji;
  final String subtitle;
  final bool hasData;
  const _LevelConfig({
    required this.id,
    required this.emoji,
    required this.subtitle,
    required this.hasData,
  });
}

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App bar ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text('📚', style: TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppStrings.appName,
                                style: AppTextStyles.headlineLarge),
                            Text(AppStrings.appTagline,
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _OverallProgressCard(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // ── Levels list ───────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final cfg = _levelConfigs[i];
                    return _LevelCard(config: cfg, index: i)
                        .animate()
                        .fadeIn(delay: (80 * i).ms, duration: 400.ms)
                        .slideY(begin: 0.2, end: 0);
                  },
                  childCount: _levelConfigs.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

// ── Overall progress card ──────────────────────────────────────────────────

class _OverallProgressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressCubit, ProgressState>(
      builder: (context, state) {
        final p = state.progress;
        final totalWords = p.totalWordsLearned(100);
        final levels = p.completedLevelsCount(100);
        final quizzes = p.completedQuizzes.length;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(value: '$totalWords', label: 'Words'),
              _Divider(),
              _StatItem(value: '$levels', label: 'Levels'),
              _Divider(),
              _StatItem(value: '$quizzes', label: 'Quizzes'),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.displayMedium
                .copyWith(color: Colors.white, fontSize: 28)),
        Text(label,
            style: AppTextStyles.bodySmall
                .copyWith(color: Colors.white70)),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(height: 36, width: 1, color: Colors.white24);
}

// ── Level card ────────────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  final _LevelConfig config;
  final int index;
  const _LevelCard({required this.config, required this.index});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressCubit, ProgressState>(
      builder: (context, state) {
        final p = state.progress;
        final wordsDone = p.wordIndexForLevel(config.id);
        final isCompleted = wordsDone >= 100;
        final isLocked = !config.hasData ||
            (config.id > 1 && p.wordIndexForLevel(config.id - 1) < 100);
        final progress = wordsDone / 100.0;
        final color = AppColors.levelColor(config.id);

        return GestureDetector(
          onTap: isLocked
              ? () => _showLockedSnackbar(context)
              : () => Navigator.pushNamed(
                    context,
                    '/level-detail',
                    arguments: config.id,
                  ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCompleted
                    ? color.withOpacity(0.4)
                    : AppColors.surfaceLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Emoji circle
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? AppColors.locked.withOpacity(0.2)
                            : color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: isLocked
                            ? const Icon(Icons.lock_rounded,
                                color: AppColors.locked, size: 24)
                            : Text(config.emoji,
                                style: const TextStyle(fontSize: 26)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${AppStrings.level} ${config.id}',
                                style: AppTextStyles.titleLarge.copyWith(
                                  color: isLocked
                                      ? AppColors.textHint
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              AppBadge(
                                label: AppStrings.levelTitle(config.id),
                                color: isLocked ? AppColors.locked : color,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isLocked
                                ? (config.hasData
                                    ? 'Complete Level ${config.id - 1} to unlock'
                                    : 'Coming soon')
                                : config.subtitle,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    // Arrow / completed checkmark
                    Icon(
                      isCompleted
                          ? Icons.check_circle_rounded
                          : isLocked
                              ? Icons.lock_rounded
                              : Icons.arrow_forward_ios_rounded,
                      color: isCompleted
                          ? color
                          : isLocked
                              ? AppColors.locked
                              : AppColors.textHint,
                      size: 20,
                    ),
                  ],
                ),

                if (!isLocked) ...[
                  const SizedBox(height: 16),
                  AppProgressBar(
                    value: progress,
                    color: color,
                    height: 6,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$wordsDone / 100 words',
                        style: AppTextStyles.bodySmall,
                      ),
                      if (isCompleted)
                        AppBadge(
                          label: 'Complete',
                          color: AppColors.success,
                          icon: Icons.check_rounded,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLockedSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          config.hasData
              ? 'Complete Level ${config.id - 1} first!'
              : 'Coming soon!',
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
