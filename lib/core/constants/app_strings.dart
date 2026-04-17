// ─────────────────────────────────────────────
// lib/core/constants/app_strings.dart
// ─────────────────────────────────────────────

class AppStrings {
  AppStrings._();

  static const String appName = 'VocabMaster';
  static const String appTagline = 'Learn English Vocabulary';

  // Navigation
  static const String home = 'Home';
  static const String levels = 'Levels';
  static const String quiz = 'Quiz';
  static const String progress = 'Progress';

  // Vocabulary
  static const String wordOf = 'Word';
  static const String pronunciation = 'Pronunciation';
  static const String translation = 'Translation';
  static const String nextWord = 'Next Word';
  static const String prevWord = 'Previous';
  static const String flipCard = 'Tap to flip';
  static const String levelComplete = 'Level Complete!';
  static const String wordsLearned = 'Words Learned';

  // Quiz
  static const String startQuiz = 'Start Quiz';
  static const String quizTime = 'Quiz Time!';
  static const String correct = 'Correct!';
  static const String wrong = 'Wrong!';
  static const String nextQuestion = 'Next';
  static const String finishQuiz = 'Finish Quiz';
  static const String yourScore = 'Your Score';
  static const String quizComplete = 'Quiz Complete!';
  static const String tryAgain = 'Try Again';
  static const String backToLevel = 'Back to Level';
  static const String locked = 'Locked';
  static const String unlocked = 'Unlocked';
  static const String finalQuiz = 'Final Quiz';
  static const String miniQuiz = 'Mini Quiz';
  static const String completeLevelToUnlock = 'Complete all words to unlock';

  // Progress
  static const String progressTitle = 'My Progress';
  static const String totalWords = 'Total Words';
  static const String completedLevels = 'Completed Levels';
  static const String quizzesPassed = 'Quizzes Passed';
  static const String overallProgress = 'Overall Progress';

  // Levels
  static const String level = 'Level';
  static const String beginner = 'Beginner';
  static const String elementary = 'Elementary';
  static const String intermediate = 'Intermediate';
  static const String upperIntermediate = 'Upper Intermediate';
  static const String advanced = 'Advanced';

  static String levelTitle(int level) {
    switch (level) {
      case 1: return beginner;
      case 2: return elementary;
      case 3: return intermediate;
      case 4: return upperIntermediate;
      case 5: return advanced;
      default: return 'Level $level';
    }
  }
}

// ─────────────────────────────────────────────
// lib/core/constants/app_routes.dart
// ─────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String home = '/home';
  static const String levels = '/levels';
  static const String vocabulary = '/vocabulary';
  static const String miniQuiz = '/mini-quiz';
  static const String finalQuiz = '/final-quiz';
  static const String quizResult = '/quiz-result';
  static const String levelComplete = '/level-complete';
  static const String progress = '/progress';
}
