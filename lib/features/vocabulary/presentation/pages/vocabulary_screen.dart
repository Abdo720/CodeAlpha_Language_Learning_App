// ─────────────────────────────────────────────────────────────────────────────
// lib/features/vocabulary/presentation/pages/vocabulary_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/vocabulary_entities.dart';
import '../bloc/vocabulary_cubit.dart';
import '../../../quiz/domain/entities/quiz_entities.dart';
import '../../../quiz/presentation/pages/quiz_screen.dart';

class VocabularyScreen extends StatefulWidget {
  final int levelId;
  const VocabularyScreen({super.key, required this.levelId});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    ));
    context.read<VocabularyCubit>().loadLevel(widget.levelId);
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    context.read<VocabularyCubit>().flipCard();
    if (_flipController.isCompleted) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: BlocBuilder<VocabularyCubit, VocabularyState>(
          builder: (context, state) {
            if (state is VocabularyLoaded) {
              return Text(
                'Level ${widget.levelId} • Word ${state.currentIndex + 1}/${state.totalWords}',
                style: AppTextStyles.titleMedium,
              );
            }
            return const SizedBox();
          },
        ),
      ),
      body: BlocConsumer<VocabularyCubit, VocabularyState>(
        listener: (context, state) {
          if (state is VocabularyLoaded) {
            if (state.batchCompleted) {
              // Navigate to mini quiz after short delay
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  Navigator.pushNamed(
                    context,
                    '/quiz',
                    arguments: QuizRouteArgs(
                      levelId: widget.levelId,
                      quizIndex: state.completedBatchIndex ?? 0,
                      type: QuizType.mini,
                      fromVocab: true,
                    ),
                  ).then((_) {
                    context.read<VocabularyCubit>().resumeAfterQuiz();
                  });
                }
              });
            }
            if (state.levelCompleted) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  _showLevelCompleteDialog(context);
                }
              });
            }
          }
        },
        builder: (context, state) {
          if (state is VocabularyLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is VocabularyError) {
            return Center(child: Text(state.message));
          }
          if (state is VocabularyLoaded) {
            return _VocabBody(
              state: state,
              flipAnimation: _flipAnimation,
              onFlip: _flip,
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  void _showLevelCompleteDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Level Complete!',
            textAlign: TextAlign.center),
        content: Text(
          'Amazing! You\'ve learned all 100 words!\n\nFinal quizzes are now unlocked.',
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Go to Level Page'),
          ),
        ],
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────

class _VocabBody extends StatelessWidget {
  final VocabularyLoaded state;
  final Animation<double> flipAnimation;
  final VoidCallback onFlip;
  const _VocabBody({
    required this.state,
    required this.flipAnimation,
    required this.onFlip,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.levelColor(state.levelId);
    return Column(
      children: [
        // ── Progress bar ─────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppProgressBar(
            value: state.progress,
            color: color,
            height: 6,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Batch ${state.currentBatch + 1} / ${(state.totalWords / 20).ceil()}',
                style: AppTextStyles.bodySmall,
              ),
              Text(
                '${(state.progress * 100).toInt()}%',
                style: AppTextStyles.bodySmall.copyWith(color: color),
              ),
            ],
          ),
        ),

        // ── Flashcard ─────────────────────────────────────────────────────
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GestureDetector(
              onTap: onFlip,
              child: AnimatedBuilder(
                animation: flipAnimation,
                builder: (context, child) {
                  final angle = flipAnimation.value * math.pi;
                  final showFront = flipAnimation.value < 0.5;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: showFront
                        ? _CardFront(word: state.currentWord, color: color)
                        : Transform(
                            alignment: Alignment.center,
                            transform:
                                Matrix4.identity()..rotateY(math.pi),
                            child: _CardBack(
                                word: state.currentWord, color: color),
                          ),
                  );
                },
              ),
            )
                .animate(key: ValueKey(state.currentIndex))
                .fadeIn(duration: 300.ms)
                .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
          ),
        ),

        // ── Navigation buttons ────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Row(
            children: [
              // Previous
              IconButton.outlined(
                onPressed: state.currentIndex > 0
                    ? () {
                        context.read<VocabularyCubit>().previousWord();
                      }
                    : null,
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  fixedSize: const Size(56, 56),
                  side: const BorderSide(color: AppColors.surfaceLight),
                ),
              ),
              const SizedBox(width: 16),
              // Next
              Expanded(
                child: AppButton(
                  label: state.currentIndex + 1 >= state.totalWords
                      ? 'Finish'
                      : 'Next Word',
                  icon: Icon(
                    state.currentIndex + 1 >= state.totalWords
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    context.read<VocabularyCubit>().nextWord();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Flashcard front (English word) ────────────────────────────────────────

class _CardFront extends StatelessWidget {
  final WordEntity word;
  final Color color;
  const _CardFront({required this.word, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('EN',
                style: AppTextStyles.labelSmall.copyWith(color: color)),
          ),
          const SizedBox(height: 24),
          Text(
            word.word,
            style: AppTextStyles.flashcardWord,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.volume_up_rounded,
                  size: 16, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text(
                '/${word.pronunciation}/',
                style: AppTextStyles.flashcardPronunciation,
              ),
            ],
          ),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.touch_app_rounded,
                  size: 16, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text('Tap to reveal translation',
                  style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Flashcard back (Arabic translation) ──────────────────────────────────

class _CardBack extends StatelessWidget {
  final WordEntity word;
  final Color color;
  const _CardBack({required this.word, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark.withOpacity(0.3), AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('AR',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.primaryLight)),
          ),
          const SizedBox(height: 24),
          Text(
            word.translation,
            style: AppTextStyles.flashcardTranslation,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            width: 80,
            color: AppColors.surfaceLight,
          ),
          const SizedBox(height: 20),
          Text(
            word.word,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '/${word.pronunciation}/',
            style: AppTextStyles.flashcardPronunciation,
          ),
        ],
      ),
    );
  }
}



