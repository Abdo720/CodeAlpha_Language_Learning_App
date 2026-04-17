// ─────────────────────────────────────────────────────────────────────────────
// lib/features/quiz/presentation/pages/quiz_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../bloc/quiz_cubit.dart';
import '../../domain/entities/quiz_entities.dart';

// Route args shape (same as used in level_detail_screen.dart)
class QuizRouteArgs {
  final int levelId;
  final int quizIndex;
  final QuizType type;
  final bool fromVocab;
  const QuizRouteArgs({
    required this.levelId,
    required this.quizIndex,
    required this.type,
    this.fromVocab = false,
  });
}

class QuizScreen extends StatefulWidget {
  final QuizRouteArgs args;
  const QuizScreen({super.key, required this.args});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    context.read<QuizCubit>().loadQuiz(
          levelId: widget.args.levelId,
          quizIndex: widget.args.quizIndex,
          type: widget.args.type,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<QuizCubit, QuizState>(
        builder: (context, state) {
          if (state is QuizLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is QuizError) {
            return Center(child: Text(state.message));
          }
          if (state is QuizInProgress) {
            return _QuizInProgressView(state: state);
          }
          if (state is QuizCompleted) {
            return _QuizResultView(
              state: state,
              fromVocab: widget.args.fromVocab,
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// In-progress view
// ─────────────────────────────────────────────────────────────────────────────

class _QuizInProgressView extends StatelessWidget {
  final QuizInProgress state;
  const _QuizInProgressView({required this.state});

  @override
  Widget build(BuildContext context) {
    final q = state.currentQuestion;
    final isFinal = state.quiz.type == QuizType.finalQuiz;
    final color = isFinal ? AppColors.warning : AppColors.primary;
    final progress =
        (state.currentQuestionIndex + 1) / state.totalQuestions;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppProgressBar(
                    value: progress,
                    color: color,
                    height: 8,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.currentQuestionIndex + 1}/${state.totalQuestions}',
                    style: AppTextStyles.labelLarge,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            AppBadge(
              label: isFinal ? '🏆 Final Quiz' : '⚡ Mini Quiz',
              color: color,
            ),
            const SizedBox(height: 24),

            // ── Question ─────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.question,
                      style: AppTextStyles.quizQuestion,
                    )
                        .animate(key: ValueKey(state.currentQuestionIndex))
                        .fadeIn(duration: 300.ms)
                        .slideX(begin: 0.1, end: 0),
                    const SizedBox(height: 32),

                    // ── Options ──────────────────────────────────────────
                    ...List.generate(
                      q.options.length,
                      (i) => _OptionTile(
                        option: q.options[i],
                        index: i,
                        state: state,
                        accentColor: color,
                      )
                          .animate(
                              key: ValueKey(
                                  '${state.currentQuestionIndex}-$i'))
                          .fadeIn(
                              delay: (80 * i).ms, duration: 300.ms)
                          .slideX(begin: 0.1, end: 0),
                    ),
                  ],
                ),
              ),
            ),

            // ── Feedback banner ──────────────────────────────────────────
            if (state.showFeedback) ...[
              const SizedBox(height: 16),
              _FeedbackBanner(isCorrect: state.lastAnswerCorrect ?? false),
              const SizedBox(height: 16),
              AppButton(
                label: state.currentQuestionIndex + 1 >=
                        state.totalQuestions
                    ? 'See Results'
                    : 'Next Question',
                icon: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white),
                onPressed: () =>
                    context.read<QuizCubit>().nextQuestion(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Option tile ───────────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final String option;
  final int index;
  final QuizInProgress state;
  final Color accentColor;
  const _OptionTile({
    required this.option,
    required this.index,
    required this.state,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor = AppColors.surface;
    Color borderColor = AppColors.surfaceLight;
    Color textColor = AppColors.textPrimary;
    Widget? trailing;

    if (state.showFeedback) {
      if (index == state.currentQuestion.correctIndex) {
        bgColor = AppColors.correct.withOpacity(0.15);
        borderColor = AppColors.correct;
        textColor = AppColors.correct;
        trailing = const Icon(Icons.check_circle_rounded,
            color: AppColors.correct, size: 20);
      } else if (index == state.selectedAnswerIndex &&
          index != state.currentQuestion.correctIndex) {
        bgColor = AppColors.incorrect.withOpacity(0.15);
        borderColor = AppColors.incorrect;
        textColor = AppColors.incorrect;
        trailing = const Icon(Icons.cancel_rounded,
            color: AppColors.incorrect, size: 20);
      }
    } else if (index == state.selectedAnswerIndex) {
      bgColor = accentColor.withOpacity(0.15);
      borderColor = accentColor;
      textColor = AppColors.textPrimary;
    }

    return GestureDetector(
      onTap: state.showFeedback
          ? null
          : () => context.read<QuizCubit>().selectAnswer(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            // Index badge
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: borderColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index), // A B C D
                  style: AppTextStyles.labelLarge
                      .copyWith(color: textColor, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                option,
                style: AppTextStyles.quizOption.copyWith(color: textColor),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}

// ── Feedback banner ───────────────────────────────────────────────────────

class _FeedbackBanner extends StatelessWidget {
  final bool isCorrect;
  const _FeedbackBanner({required this.isCorrect});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect
            ? AppColors.correct.withOpacity(0.15)
            : AppColors.incorrect.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCorrect ? AppColors.correct : AppColors.incorrect,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: isCorrect ? AppColors.correct : AppColors.incorrect,
          ),
          const SizedBox(width: 12),
          Text(
            isCorrect ? '✓ Correct!' : '✗ Incorrect',
            style: AppTextStyles.titleMedium.copyWith(
              color: isCorrect ? AppColors.correct : AppColors.incorrect,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.2, end: 0);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Result view
// ─────────────────────────────────────────────────────────────────────────────

class _QuizResultView extends StatelessWidget {
  final QuizCompleted state;
  final bool fromVocab;
  const _QuizResultView({required this.state, required this.fromVocab});

  @override
  Widget build(BuildContext context) {
    final pct = state.percentage;
    final passed = state.passed;
    final color = passed ? AppColors.success : AppColors.error;
    final isFinal = state.quiz.type == QuizType.finalQuiz;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),

            // ── Score circle ─────────────────────────────────────────────
            _ScoreCircle(pct: pct, color: color)
                .animate()
                .scale(
                    begin: const Offset(0.5, 0.5),
                    duration: 500.ms,
                    curve: Curves.elasticOut),
            const SizedBox(height: 24),

            Text(
              passed ? '🎉 Great Job!' : '😅 Keep Trying!',
              style: AppTextStyles.displayMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 8),
            Text(
              passed
                  ? 'You passed the quiz!'
                  : 'You need 60% to pass. Review the words and try again!',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 32),

            // ── Stats row ─────────────────────────────────────────────────
            _StatsRow(state: state)
                .animate()
                .fadeIn(delay: 350.ms)
                .slideY(begin: 0.2, end: 0),

            const Spacer(),

            // ── Buttons ───────────────────────────────────────────────────
            Column(
              children: [
                if (!passed)
                  AppButton(
                    label: 'Try Again',
                    icon: const Icon(Icons.refresh_rounded,
                        color: Colors.white),
                    onPressed: () =>
                        context.read<QuizCubit>().restartQuiz(),
                  ),
                const SizedBox(height: 12),
                AppButton(
                  label: fromVocab && !isFinal
                      ? 'Continue Learning'
                      : 'Back to Level',
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ).animate().fadeIn(delay: 500.ms),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ScoreCircle extends StatelessWidget {
  final double pct;
  final Color color;
  const _ScoreCircle({required this.pct, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: pct,
            strokeWidth: 12,
            backgroundColor: AppColors.surfaceLight,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(pct * 100).toInt()}%',
                style: AppTextStyles.displayLarge.copyWith(color: color),
              ),
              Text('Score', style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final QuizCompleted state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCol(
              value: '${state.score}',
              label: 'Correct',
              color: AppColors.correct),
          _Divider(),
          _StatCol(
              value: '${state.total - state.score}',
              label: 'Wrong',
              color: AppColors.error),
          _Divider(),
          _StatCol(
              value: '${state.total}',
              label: 'Total',
              color: AppColors.primary),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCol(
      {required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.headlineLarge.copyWith(color: color)),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(height: 32, width: 1, color: AppColors.surfaceLight);
}
